//==============================================================================
// File        : sim_main.cpp
// Description : Verilator C++ simulation wrapper for mos6502_core
//               – Drives clk and reset
//               – Runs for 1000 clock cycles
//               – Prints PC and accumulator every 10 cycles
//               – Writes verilator_trace.csv  (cycle, pc, accumulator)
//               – VCD tracing to verilator_waves.vcd via VerilatedVcdC
//==============================================================================

#include <cstdio>
#include <cstdlib>
#include <memory>

// Verilator headers
#include "Vmos6502_core.h"
#include "verilated.h"
#include "verilated_vcd_c.h"

//------------------------------------------------------------------------------
// Simulation parameters
//------------------------------------------------------------------------------
static constexpr unsigned long TOTAL_CYCLES    = 1000;
static constexpr unsigned long PRINT_INTERVAL  = 10;
static constexpr unsigned long RESET_CYCLES    = 4;     // hold reset for 4 clk cycles
static constexpr double        CLK_PERIOD_NS   = 10.0;  // 100 MHz

int main(int argc, char** argv) {

    // ---- Verilator context initialisation --------------------------------
    Verilated::commandArgs(argc, argv);
    Verilated::traceEverOn(true);                       // enable VCD tracing

    // ---- DUT instantiation ------------------------------------------------
    auto dut = std::make_unique<Vmos6502_core>();

    // ---- VCD trace setup --------------------------------------------------
    auto tfp = std::make_unique<VerilatedVcdC>();
    dut->trace(tfp.get(), 99);                          // trace 99 levels deep
    tfp->open("verilator_waves.vcd");

    // ---- CSV trace file ---------------------------------------------------
    FILE* csv = std::fopen("verilator_trace.csv", "w");
    if (!csv) {
        std::fprintf(stderr, "ERROR: cannot open verilator_trace.csv for writing\n");
        return EXIT_FAILURE;
    }
    std::fprintf(csv, "cycle,pc,accumulator\n");

    // ---- Initial signal values --------------------------------------------
    vluint64_t sim_time = 0;                            // simulation time in ps-units
    unsigned long cycle = 0;

    dut->clk   = 0;
    dut->reset = 1;                                     // assert reset at t=0
    dut->eval();
    tfp->dump(sim_time);

    // ---- Header -----------------------------------------------------------
    std::printf("============================================\n");
    std::printf(" Verilator – mos6502_core simulation\n");
    std::printf("============================================\n");
    std::printf(" %-8s  %-8s  %-12s\n", "Cycle", "PC", "Accumulator");
    std::printf("--------------------------------------------\n");

    // ---- Main simulation loop ---------------------------------------------
    while (cycle < TOTAL_CYCLES) {

        // ---- Rising edge ---------------------------------------------------
        dut->clk = 1;
        sim_time += static_cast<vluint64_t>(CLK_PERIOD_NS / 2 * 1000);  // half-period
        dut->eval();
        tfp->dump(sim_time);

        // ---- Release reset after RESET_CYCLES rising edges -----------------
        if (cycle == RESET_CYCLES) {
            dut->reset = 0;
        }

        // ---- Sample outputs on the rising edge -----------------------------
        unsigned int pc  = dut->pc_out;
        unsigned int acc = dut->accumulator_out;

        // Write every cycle to CSV
        std::fprintf(csv, "%lu,0x%04X,0x%03X\n", cycle, pc, acc);

        // Print every PRINT_INTERVAL cycles
        if (cycle % PRINT_INTERVAL == 0) {
            std::printf(" %-8lu  0x%04X    0x%03X\n", cycle, pc, acc);
        }

        // ---- Falling edge --------------------------------------------------
        dut->clk = 0;
        sim_time += static_cast<vluint64_t>(CLK_PERIOD_NS / 2 * 1000);
        dut->eval();
        tfp->dump(sim_time);

        cycle++;
    }

    // ---- Cleanup ----------------------------------------------------------
    std::printf("--------------------------------------------\n");
    std::printf(" Simulation finished after %lu cycles.\n", cycle);
    std::printf("============================================\n");

    tfp->close();
    std::fclose(csv);
    dut->final();

    return EXIT_SUCCESS;
}
