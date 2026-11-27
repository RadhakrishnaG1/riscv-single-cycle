`timescale 1ns/1ps

module immgen (
    input  [31:0] instr,
    input  [1:0]  imm_sel,      // 00 I, 01 S, 10 B, 11 J
    output reg [31:0] imm
);
    always @(*) begin
        case (imm_sel)
            // I-type: addi, lw
            2'b00: imm = {{20{instr[31]}}, instr[31:20]};
            // S-type: sw
            2'b01: imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};
            // B-type: beq     sign      imm12      imm11     imm[10:5]     imm[4:1]   bit0
            2'b10: imm = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};
            // J-type: jal     sign      imm20      imm[19:12]    imm11      imm[10:1]   bit0
            2'b11: imm = {{11{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};
        endcase
    end
endmodule