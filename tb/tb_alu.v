`timescale 1ns/1ps
module tb;
  reg  [31:0] a, b;
  reg  [2:0]  ctrl;
  wire [31:0] y;
  wire        zero;

  alu dut(.a(a), .b(b), .alu_ctrl(ctrl), .result(y), .zero(zero));

  task check(input [2:0] c, input [31:0] x, input [31:0] z, input [31:0] exp);
    begin
      ctrl = c; a = x; b = z; #1;
      if (y !== exp)
        $display("FAIL ctrl=%b a=%h b=%h got=%h exp=%h", c, x, z, y, exp);
      else if (zero !== (exp == 0))
        $display("FAIL zero flag wrong: zero=%b", zero);
      else
        $display("pass ctrl=%b", c);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb);

    //     op      a             b         expected
    check(3'b000, 5,            3,        8);             // ADD
    check(3'b001, 3,            5,        32'hFFFFFFFE);  // SUB: 3-5 = -2
    check(3'b001, 5,            5,        0);             // SUB: 5-5 = 0 (zero flag)
    check(3'b010, 32'hF0F0,     32'hFF00, 32'hF000);      // AND
    check(3'b011, 32'hF0F0,     32'h0F0F, 32'hFFFF);      // OR
    check(3'b101, 32'hFFFFFFFF, 1,        1);             // SLT: -1 < 1

    $finish;
  end
endmodule