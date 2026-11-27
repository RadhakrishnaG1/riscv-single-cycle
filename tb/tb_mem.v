`timescale 1ns/1ps

module tb;
  reg clk = 0;
  always #5 clk = ~clk;

  // instruction memory
  reg  [31:0] pc;
  wire [31:0] instr;
  imem im(.addr(pc), .instr(instr));

  // data memory
  reg         we;
  reg  [31:0] addr, wdata;
  wire [31:0] rdata;
  dmem dm(.clk(clk), .we(we), .addr(addr), .wdata(wdata), .rdata(rdata));

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    we = 0; addr = 0; wdata = 0;

    // ---- imem: read the 3 instructions ----
    pc = 0; #1;
    if (instr === 32'h00500093) $display("pass imem addr 0");
    else $display("FAIL imem addr 0: got %h", instr);

    pc = 4; #1;
    if (instr === 32'h00A00113) $display("pass imem addr 4");
    else $display("FAIL imem addr 4: got %h", instr);

    pc = 8; #1;
    if (instr === 32'h002081B3) $display("pass imem addr 8");
    else $display("FAIL imem addr 8: got %h", instr);

    // ---- dmem: store 42 at address 8, read it back ----
    we = 1; addr = 8; wdata = 42;
    @(posedge clk); #1;
    we = 0;
    if (rdata === 42) $display("pass dmem store/load");
    else $display("FAIL dmem: got %0d", rdata);

    // ---- dmem: store 7 at address 12, make sure address 8 is unchanged ----
    we = 1; addr = 12; wdata = 7;
    @(posedge clk); #1;
    we = 0;
    addr = 8; #1;
    if (rdata === 42) $display("pass dmem other address untouched");
    else $display("FAIL dmem addr 8 changed to %0d", rdata);

    $finish;
  end
endmodule