`timescale 1ns/1ps

module tb;
  reg  [31:0] instr;
  reg  [1:0]  imm_sel;
  wire [31:0] imm;

  immgen dut(.instr(instr), .imm_sel(imm_sel), .imm(imm));

  task check(input [1:0] sel, input [31:0] i, input [31:0] exp);
    begin
      imm_sel = sel; instr = i; #1;
      if (imm !== exp)
        $display("FAIL sel=%b instr=%h got=%h exp=%h", sel, i, imm, exp);
      else
        $display("pass sel=%b instr=%h", sel, i);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);

    // I-type: addi x1, x0, 5  -> imm = 5
    check(2'b00, 32'h00500093, 32'd5);
    // I-type: addi x1, x0, -1 -> imm = -1 
    check(2'b00, 32'hFFF00093, 32'hFFFFFFFF);
    // S-type: sw x2, 8(x1)    -> imm = 8
    check(2'b01, 32'h0020A423, 32'd8);
    // S-type with negative offset: imm = -4
    check(2'b01, 32'hFE20AE23, 32'hFFFFFFFC);
        // B-type: beq x1, x2, 8    -> imm = 8
    check(2'b10, 32'h00208463, 32'd8);
    // B-type: beq x1, x2, -4   -> imm = -4
    check(2'b10, 32'hFE208EE3, 32'hFFFFFFFC);
    // J-type: jal x1, 8        -> imm = 8
    check(2'b11, 32'h008000EF, 32'd8);
    // J-type: jal x1, -8       -> imm = -8
    check(2'b11, 32'hFF9FF0EF, 32'hFFFFFFF8);

    $finish;
  end
endmodule