//==============================================================================
// File        : mos6502_tb.v
// Description : Icarus Verilog testbench for mos6502_core
//               – 100 MHz clock (10 ns period)
//               – Active-high reset held for 20 ns then released
//               – Runs for 500 ns total, capturing all register outputs
//               – VCD waveform dump to mos6502_waves.vcd
//               – Cycle-by-cycle $display of PC and Accumulator
//               – Checks PC == 0x0000 immediately after reset de-assertion
//==============================================================================

`timescale 1ns / 1ps

module mos6502_tb;

    //------------------------------------------------------------------
    // DUT port mirrors
    //------------------------------------------------------------------
    reg         clk;
    reg         reset;
    wire [15:0] pc_out;
    wire [8:0]  accumulator_out;          // 9-bit per spec

    //------------------------------------------------------------------
    // DUT instantiation
    //------------------------------------------------------------------
    mos6502_core DUT (
        .clk             (clk),
        .reset           (reset),
        .pc_out          (pc_out),
        .accumulator_out (accumulator_out)
    );

    //------------------------------------------------------------------
    // Clock generation – 100 MHz (period = 10 ns)
    //------------------------------------------------------------------
    initial clk = 1'b0;
    always #5 clk = ~clk;                // toggle every 5 ns

    //------------------------------------------------------------------
    // Cycle counter (updated on every rising edge)
    //------------------------------------------------------------------
    integer cycle_count;

    initial cycle_count = 0;

    always @(posedge clk) begin
        cycle_count <= cycle_count + 1;
    end

    //------------------------------------------------------------------
    // VCD waveform capture
    //------------------------------------------------------------------
    initial begin
        $dumpfile("mos6502_waves.vcd");
        $dumpvars(0, mos6502_tb);
    end

    //------------------------------------------------------------------
    // Cycle-by-cycle display of PC and Accumulator
    //------------------------------------------------------------------
    always @(posedge clk) begin
        $display("[%0t ns] Cycle %0d : PC = 0x%04h  Accumulator = 0x%03h",
                 $time, cycle_count, pc_out, accumulator_out);
    end

    //------------------------------------------------------------------
    // Stimulus: reset sequence + post-reset check + simulation end
    //------------------------------------------------------------------
    initial begin
        // ------ Apply reset ------
        reset = 1'b1;
        $display("---------------------------------------------------");
        $display(" MOS 6502 Core Testbench — Simulation Start");
        $display("---------------------------------------------------");
        $display("[%0t ns] Asserting RESET", $time);

        // Hold reset for 20 ns (2 full clock cycles)
        #20;
        reset = 1'b0;
        $display("[%0t ns] De-asserting RESET", $time);

        // ------ Post-reset check on next rising clock edge ------
        @(posedge clk);
        #1;  // small delta to let combinational logic settle
        if (pc_out !== 16'h0000) begin
            $display("*** ERROR: PC after reset = 0x%04h, expected 0x0000 ***",
                     pc_out);
        end else begin
            $display("--- CHECK PASSED: PC after reset = 0x0000 ---");
        end

        // ------ Let simulation run until 500 ns total ------
        #(500 - $time);

        $display("---------------------------------------------------");
        $display(" Simulation complete at %0t ns", $time);
        $display("---------------------------------------------------");
        $finish;
    end

    //------------------------------------------------------------------
    // Safety watchdog – stop if something goes wrong
    //------------------------------------------------------------------
    initial begin
        #600;  // absolute backstop slightly past 500 ns
        $display("*** WATCHDOG: Simulation exceeded 600 ns – forcing stop ***");
        $finish;
    end

endmodule
