`timescale 1ns/1ps

module tb;
  reg  [6:0] opcode;
  reg  [2:0] funct3;
  reg        funct7_5;
  wire       reg_write, alu_src, mem_write, branch, jump;
  wire [1:0] imm_sel, result_src;
  wire [2:0] alu_ctrl;

  control dut(.opcode(opcode), .funct3(funct3), .funct7_5(funct7_5),
              .reg_write(reg_write), .imm_sel(imm_sel), .alu_src(alu_src),
              .mem_write(mem_write), .result_src(result_src),
              .branch(branch), .jump(jump), .alu_ctrl(alu_ctrl));

  // all outputs glued into one 12-bit value
  wire [11:0] out = {reg_write, imm_sel, alu_src, mem_write,
                     result_src, branch, jump, alu_ctrl};

  task check(input [6:0] op, input [2:0] f3, input f7, input [11:0] exp);
    begin
      opcode = op; funct3 = f3; funct7_5 = f7; #1;
      if (out !== exp)
        $display("FAIL op=%b f3=%b: got %b exp %b", op, f3, out, exp);
      else
        $display("pass op=%b f3=%b", op, f3);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    //     opcode      f3     f7  rw imm as mw res b j alu
    check(7'b0110011, 3'b000, 0, 12'b1_00_0_0_00_0_0_000);  // add
    check(7'b0110011, 3'b000, 1, 12'b1_00_0_0_00_0_0_001);  // sub
    check(7'b0110011, 3'b111, 0, 12'b1_00_0_0_00_0_0_010);  // and
    check(7'b0110011, 3'b110, 0, 12'b1_00_0_0_00_0_0_011);  // or
    check(7'b0110011, 3'b010, 0, 12'b1_00_0_0_00_0_0_101);  // slt
    check(7'b0010011, 3'b000, 0, 12'b1_00_1_0_00_0_0_000);  // addi
    check(7'b0000011, 3'b010, 0, 12'b1_00_1_0_01_0_0_000);  // lw
    check(7'b0100011, 3'b010, 0, 12'b0_01_1_1_00_0_0_000);  // sw
    check(7'b1100011, 3'b000, 0, 12'b0_10_0_0_00_1_0_001);  // beq
    check(7'b1101111, 3'b000, 0, 12'b1_11_0_0_10_0_1_000);  // jal
    $finish;
  end
endmodule