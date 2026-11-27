`timescale 1ns/1ps

module imem (
    input  [31:0] addr,      // the PC
    output [31:0] instr
);
    reg [31:0] mem [0:255];  // 256 words = 1 KB

    initial $readmemh("programs/prog.hex", mem);   // load the program

    assign instr = mem[addr[9:2]];                 // read: instant
endmodule