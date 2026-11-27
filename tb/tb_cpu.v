`timescale 1ns/1ps

module tb;
  reg clk = 0;
  always #5 clk = ~clk;

  reg reset;

  riscv_top dut (.clk(clk), .reset(reset));

  task check_reg(input [4:0] r, input [31:0] exp);
    begin
    if (dut.rf.regs[r] === exp) $display("pass x%0d = %0d", r, exp);
    else $display("FAIL x%0d = %0d (expected %0d)", r, dut.rf.regs[r], exp);
    end
  endtask
 

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);

    // hold reset for one clock edge -> PC = 0
    reset = 1;
    @(posedge clk); #1;
    reset = 0;

     // run long enough to reach the final loop
    repeat (20) @(posedge clk);
    #1;

    check_reg(1, 5);
    check_reg(2, 12);
    check_reg(3, 7);
    check_reg(4, 4);
    check_reg(5, 13);
    check_reg(6, 1);
    check_reg(7, 7);      // lw read back what sw stored
    check_reg(8, 0);      // skipped by taken beq
    check_reg(9, 44);     // jal saved return address
    check_reg(10, 0);     // skipped by jal
    check_reg(11, 1);     // reached after not-taken beq

    if (dut.dm.mem[2] === 7) $display("pass mem[8] = 7");
    else $display("FAIL mem[8] = %0d", dut.dm.mem[2]);

    if (dut.pc === 56) $display("pass PC stuck at 56 (halt loop)");
    else $display("FAIL PC = %0d", dut.pc);

    $finish;
  end
endmodule