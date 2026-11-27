`timescale 1ns/1ps
module tb;
  // clock: period 10
  reg clk = 0;
  always #5 clk = ~clk;

  reg         we;
  reg  [4:0]  rs1, rs2, rd;
  reg  [31:0] wdata;
  wire [31:0] rdata1, rdata2;

  regfile dut(.clk(clk), .we(we), .rs1(rs1), .rs2(rs2), .rd(rd),
              .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2));

  // write value v into register r
  task write(input [4:0] r, input [31:0] v);
    begin
      we = 1; rd = r; wdata = v;
      @(posedge clk); #1;
      we = 0;
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    we = 0; rs1 = 0; rs2 = 0; rd = 0; wdata = 0;

    // Test 1: write two registers, read both
    write(5, 100);
    write(6, 200);
    rs1 = 5; rs2 = 6; #1;
    if (rdata1 === 100 && rdata2 === 200) $display("pass: x5=100, x6=200");
    else $display("FAIL: x5=%0d x6=%0d", rdata1, rdata2);

    // Test 2: x0 must stay 0
    write(0, 999);
    rs1 = 0; #1;
    if (rdata1 === 0) $display("pass: x0 stays 0");
    else $display("FAIL: x0=%0d", rdata1);

    // Test 3: no write when we=0
    rd = 5; wdata = 555; we = 0;
    @(posedge clk); #1;
    rs1 = 5; #1;
    if (rdata1 === 100) $display("pass: no write when we=0");
    else $display("FAIL: x5 changed to %0d", rdata1);

    $finish;
  end
endmodule