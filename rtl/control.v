`timescale 1ns/1ps

module control (
    input  [6:0] opcode,
    input  [2:0] funct3,
    input        funct7_5,        // bit 30 of the instruction
    output reg       reg_write,
    output reg [1:0] imm_sel,
    output reg       alu_src,
    output reg       mem_write,
    output reg [1:0] result_src,
    output reg       branch,
    output reg       jump,
    output reg [2:0] alu_ctrl
);
    reg [1:0] alu_op;   // 00 = add, 01 = sub, 10 = look at funct3

    // Main decoder: opcode -> control signals
    always @(*) begin
        reg_write = 0; imm_sel = 2'b00; alu_src = 0; mem_write = 0;
        result_src = 2'b00; branch = 0; jump = 0; alu_op = 2'b00;

        case (opcode)
            7'b0110011: begin reg_write = 1; alu_op = 2'b10; end                     // R-type
            7'b0010011: begin reg_write = 1; alu_src = 1; alu_op = 2'b10; end        // addi
            7'b0000011: begin reg_write = 1; alu_src = 1; result_src = 2'b01; end    // lw
            7'b0100011: begin imm_sel = 2'b01; alu_src = 1; mem_write = 1; end       // sw
            7'b1100011: begin imm_sel = 2'b10; branch = 1; alu_op = 2'b01; end       // beq
            7'b1101111: begin reg_write = 1; imm_sel = 2'b11;
                              result_src = 2'b10; jump = 1; end                      // jal
            default: ;
        endcase
    end

    // ALU decoder: alu_op + funct3 -> alu_ctrl
    always @(*) begin
        case (alu_op)
            2'b00: alu_ctrl = 3'b000;                 // add
            2'b01: alu_ctrl = 3'b001;                 // sub
            default: begin
                case (funct3)
                    3'b000: alu_ctrl = (opcode[5] & funct7_5) ? 3'b001 : 3'b000; // sub : add
                    3'b010: alu_ctrl = 3'b101;        // slt
                    3'b110: alu_ctrl = 3'b011;        // or
                    3'b111: alu_ctrl = 3'b010;        // and
                    default: alu_ctrl = 3'b000;       // add
                endcase
            end
        endcase
    end
endmodule