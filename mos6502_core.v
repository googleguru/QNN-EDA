module mos6502_core (
    input wire clk,
    input wire reset,
    output reg [15:0] pc_out,
    output reg [8:0] accumulator_out
);

    // CPU Registers
    reg [7:0] A;          // Accumulator
    reg [7:0] X;          // Index Register X
    reg [7:0] Y;          // Index Register Y
    reg [7:0] SP;         // Stack Pointer
    reg [15:0] PC;        // Program Counter
    reg [7:0] P;          // Status Register [N, V, -, B, D, I, Z, C]

    // Status Register Flags Indices
    localparam FLAG_C = 0;
    localparam FLAG_Z = 1;
    localparam FLAG_I = 2;
    localparam FLAG_D = 3;
    localparam FLAG_B = 4;
    localparam FLAG_V = 6;
    localparam FLAG_N = 7;

    // ROM (Instruction memory) - 64 bytes for simplified demo
    reg [7:0] rom [0:63];

    // ROM Initialization (Simple test program)
    initial begin
        rom[0]  = 8'hA9; rom[1]  = 8'h10; // LDA #$10 (Load A with 0x10)
        rom[2]  = 8'hA2; rom[3]  = 8'h05; // LDX #$05 (Load X with 0x05)
        rom[4]  = 8'h69; rom[5]  = 8'h20; // ADC #$20 (Add 0x20 to A)
        rom[6]  = 8'hE8;                 // INX      (Increment X)
        rom[7]  = 8'hCA;                 // DEX      (Decrement X)
        rom[8]  = 8'hAA;                 // TAX      (Transfer A to X)
        rom[9]  = 8'hA8;                 // TAY      (Transfer A to Y)
        rom[10] = 8'h4C; rom[11] = 8'h04; rom[12] = 8'h00; // JMP $0004
        // Initialize the rest with NOPs (0xEA)
        rom[13] = 8'hEA; rom[14] = 8'hEA; rom[15] = 8'hEA; rom[16] = 8'hEA;
        rom[17] = 8'hEA; rom[18] = 8'hEA; rom[19] = 8'hEA; rom[20] = 8'hEA;
        rom[21] = 8'hEA; rom[22] = 8'hEA; rom[23] = 8'hEA; rom[24] = 8'hEA;
        rom[25] = 8'hEA; rom[26] = 8'hEA; rom[27] = 8'hEA; rom[28] = 8'hEA;
        rom[29] = 8'hEA; rom[30] = 8'hEA; rom[31] = 8'hEA; rom[32] = 8'hEA;
        rom[33] = 8'hEA; rom[34] = 8'hEA; rom[35] = 8'hEA; rom[36] = 8'hEA;
        rom[37] = 8'hEA; rom[38] = 8'hEA; rom[39] = 8'hEA; rom[40] = 8'hEA;
        rom[41] = 8'hEA; rom[42] = 8'hEA; rom[43] = 8'hEA; rom[44] = 8'hEA;
        rom[45] = 8'hEA; rom[46] = 8'hEA; rom[47] = 8'hEA; rom[48] = 8'hEA;
        rom[49] = 8'hEA; rom[50] = 8'hEA; rom[51] = 8'hEA; rom[52] = 8'hEA;
        rom[53] = 8'hEA; rom[54] = 8'hEA; rom[55] = 8'hEA; rom[56] = 8'hEA;
        rom[57] = 8'hEA; rom[58] = 8'hEA; rom[59] = 8'hEA; rom[60] = 8'hEA;
        rom[61] = 8'hEA; rom[62] = 8'hEA; rom[63] = 8'hEA;
    end

    // Instruction Register and State Machine
    reg [7:0] ir;
    reg [2:0] state;

    localparam STATE_FETCH     = 3'b000;
    localparam STATE_DECODE    = 3'b001;
    localparam STATE_EXECUTE   = 3'b010;
    localparam STATE_WRITEBACK = 3'b011;

    // Temporary signals for computation
    reg [8:0] alu_sum;
    reg [15:0] jmp_target;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            PC <= 16'h0000;
            A <= 8'h00;
            X <= 8'h00;
            Y <= 8'h00;
            SP <= 8'hFD;
            P <= 8'h20; // Unused bit is always 1
            state <= STATE_FETCH;
            ir <= 8'h00;
            pc_out <= 16'h0000;
            accumulator_out <= 9'h000;
            alu_sum <= 9'h000;
            jmp_target <= 16'h0000;
        end else begin
            case (state)
                STATE_FETCH: begin
                    ir <= rom[PC[5:0]];
                    PC <= PC + 1;
                    state <= STATE_DECODE;
                end

                STATE_DECODE: begin
                    state <= STATE_EXECUTE;
                end

                STATE_EXECUTE: begin
                    case (ir)
                        8'hA9: begin // LDA Immediate
                            A <= rom[PC[5:0]];
                            P[FLAG_Z] <= (rom[PC[5:0]] == 8'h00);
                            P[FLAG_N] <= rom[PC[5:0]][7];
                            PC <= PC + 1;
                        end

                        8'hA2: begin // LDX Immediate
                            X <= rom[PC[5:0]];
                            P[FLAG_Z] <= (rom[PC[5:0]] == 8'h00);
                            P[FLAG_N] <= rom[PC[5:0]][7];
                            PC <= PC + 1;
                        end

                        8'hA0: begin // LDY Immediate
                            Y <= rom[PC[5:0]];
                            P[FLAG_Z] <= (rom[PC[5:0]] == 8'h00);
                            P[FLAG_N] <= rom[PC[5:0]][7];
                            PC <= PC + 1;
                        end

                        8'h69: begin // ADC Immediate
                            alu_sum = A + rom[PC[5:0]] + P[FLAG_C];
                            P[FLAG_V] <= ~(A[7] ^ rom[PC[5:0]][7]) & (A[7] ^ alu_sum[7]);
                            A <= alu_sum[7:0];
                            P[FLAG_C] <= alu_sum[8];
                            P[FLAG_Z] <= (alu_sum[7:0] == 8'h00);
                            P[FLAG_N] <= alu_sum[7];
                            PC <= PC + 1;
                        end

                        8'hE8: begin // INX
                            X <= X + 1;
                            P[FLAG_Z] <= ((X + 1) == 8'h00);
                            P[FLAG_N] <= (X + 1)[7];
                        end

                        8'hCA: begin // DEX
                            X <= X - 1;
                            P[FLAG_Z] <= ((X - 1) == 8'h00);
                            P[FLAG_N] <= (X - 1)[7];
                        end

                        8'hAA: begin // TAX
                            X <= A;
                            P[FLAG_Z] <= (A == 8'h00);
                            P[FLAG_N] <= A[7];
                        end

                        8'hA8: begin // TAY
                            Y <= A;
                            P[FLAG_Z] <= (A == 8'h00);
                            P[FLAG_N] <= A[7];
                        end

                        8'h4C: begin // JMP Absolute
                            jmp_target = {rom[(PC+1)[5:0]], rom[PC[5:0]]};
                            PC <= jmp_target;
                        end

                        8'hEA: begin // NOP
                            // Do nothing
                        end

                        default: begin
                            // Default to NOP
                        end
                    endcase
                    state <= STATE_WRITEBACK;
                end

                STATE_WRITEBACK: begin
                    pc_out <= PC;
                    accumulator_out <= {P[FLAG_C], A};
                    state <= STATE_FETCH;
                end
            endcase
        end
    end

endmodule
