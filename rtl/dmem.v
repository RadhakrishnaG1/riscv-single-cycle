`timescale 1ns/1ps

module dmem (
    input         clk,
    input         we,         // write enable (MemWrite)
    input  [31:0] addr,       // from the ALU
    input  [31:0] wdata,      // data to store (from register rs2)
    output [31:0] rdata       // data loaded
);
    reg [31:0] mem [0:255];

    always @(posedge clk) begin
        if (we)
            mem[addr[9:2]] <= wdata;   // write: on the clock edge
    end

    assign rdata = mem[addr[9:2]];     // read: instant
endmodule