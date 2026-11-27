`timescale 1ns/1ps
module regfile (
    input         clk,
    input         we,               // write enable
    input  [4:0]  rs1, rs2,         // which registers to read
    input  [4:0]  rd,               // which register to write
    input  [31:0] wdata,            // data to write
    output [31:0] rdata1, rdata2    // data read out
);
    reg [31:0] regs [0:31];         // 32 registers x 32 bits

    integer i;
    initial begin
        for (i = 0; i < 32; i = i + 1)
            regs[i] = 32'd0;      // start all registers at 0 (simulation only)
    end

    always @(posedge clk) begin
        if (we && rd != 5'd0)
            regs[rd] <= wdata;
    end

    assign rdata1 = (rs1 == 5'd0) ? 32'd0 : regs[rs1];
    assign rdata2 = (rs2 == 5'd0) ? 32'd0 : regs[rs2];
endmodule