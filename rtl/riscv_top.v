`timescale 1ns/1ps

module riscv_top (
    input clk,
    input reset
);
    // ---------- wires ----------
    reg  [31:0] pc;
    wire [31:0] pc_next, pc_plus4, pc_target;
    wire [31:0] instr;
    wire [31:0] rd1, rd2, imm_ext, src_b, alu_result, read_data;
    reg  [31:0] result;
    wire        zero, pc_src;
    wire        reg_write, alu_src, mem_write, branch, jump;
    wire [1:0]  imm_sel, result_src;
    wire [2:0]  alu_ctrl;

    // ---------- 1. PC register ----------
    always @(posedge clk) begin
        if (reset) pc <= 32'd0;
        else       pc <= pc_next;
    end

    // ---------- 2. Fetch ----------
    imem im (.addr(pc), .instr(instr));

    // ---------- 3. Decode ----------
    control cu (.opcode(instr[6:0]), .funct3(instr[14:12]), .funct7_5(instr[30]),
                .reg_write(reg_write), .imm_sel(imm_sel), .alu_src(alu_src),
                .mem_write(mem_write), .result_src(result_src),
                .branch(branch), .jump(jump), .alu_ctrl(alu_ctrl));

    regfile rf (.clk(clk), .we(reg_write),
                .rs1(instr[19:15]), .rs2(instr[24:20]), .rd(instr[11:7]),
                .wdata(result), .rdata1(rd1), .rdata2(rd2));

    immgen ig (.instr(instr), .imm_sel(imm_sel), .imm(imm_ext));

    // ---------- 4. Execute ----------
    assign src_b = alu_src ? imm_ext : rd2;            // SrcB mux

    alu alu0 (.a(rd1), .b(src_b), .alu_ctrl(alu_ctrl),
              .result(alu_result), .zero(zero));

    // ---------- 5. Memory ----------
    dmem dm (.clk(clk), .we(mem_write), .addr(alu_result),
             .wdata(rd2), .rdata(read_data));

    // ---------- 6. Write back (Result mux) ----------
    always @(*) begin
        case (result_src)
            2'b00:   result = alu_result;   // R-type, addi
            2'b01:   result = read_data;    // lw
            2'b10:   result = pc_plus4;     // jal (return address)
            default: result = alu_result;
        endcase
    end

    // ---------- 7. Next PC ----------
    assign pc_plus4  = pc + 32'd4;
    assign pc_target = pc + imm_ext;
    assign pc_src    = (branch & zero) | jump;
    assign pc_next   = pc_src ? pc_target : pc_plus4;   // PCNext mux
endmodule