module core #(
    parameter IMEM_DEPTH = 1024,
    parameter DMEM_DEPTH = 1024,
    parameter HEXFILE    = "sw/prog.hex"
)(
    input wire clk,
    input wire rst
);

    // ---------------- signals ----------------
    wire [31:0] pc, pc_next, pc_plus4, instr;
    wire [31:0] rs1_data, rs2_data, imm, alu_result, dmem_rdata, wb_data;
    wire        branch_taken;

    wire [6:0] opcode   = instr[6:0];
    wire [4:0] rd       = instr[11:7];
    wire [2:0] funct3   = instr[14:12];
    wire [4:0] rs1      = instr[19:15];
    wire [4:0] rs2      = instr[24:20];
    wire       funct7_5 = instr[30];

    wire       reg_write, alu_src_b, mem_read, mem_write, branch, jal, jalr;
    wire [1:0] alu_src_a, wb_sel;
    wire [3:0] alu_ctrl;

    // ---------------- fetch ----------------
    pc_reg u_pc (.clk(clk), .rst(rst), .pc_next(pc_next), .pc(pc));

    imem #(.DEPTH(IMEM_DEPTH), .HEXFILE(HEXFILE)) u_imem (.addr(pc), .instr(instr));

    // ---------------- decode ----------------
    control u_control (
        .opcode(opcode), .funct3(funct3), .funct7_5(funct7_5),
        .reg_write(reg_write), .alu_src_b(alu_src_b), .alu_src_a(alu_src_a),
        .mem_read(mem_read), .mem_write(mem_write), .wb_sel(wb_sel),
        .branch(branch), .jal(jal), .jalr(jalr), .alu_ctrl(alu_ctrl)
    );

    immgen u_immgen (.instr(instr), .imm(imm));

    regfile #(.WRITE_THROUGH(0)) u_regfile (
        .clk(clk), .we(reg_write),
        .rs1(rs1), .rs2(rs2), .rd(rd), .wd(wb_data),
        .rd1(rs1_data), .rd2(rs2_data)
    );

    // ---------------- execute ----------------
    wire [31:0] alu_a = (alu_src_a == 2'd1) ? pc :
                        (alu_src_a == 2'd2) ? 32'd0 : rs1_data;
    wire [31:0] alu_b = alu_src_b ? imm : rs2_data;

    alu u_alu (.a(alu_a), .b(alu_b), .alu_ctrl(alu_ctrl),
               .result(alu_result), .zero());

    branch_unit u_branch (.a(rs1_data), .b(rs2_data), .funct3(funct3),
                          .branch(branch), .taken(branch_taken));

    pc_logic u_pc_logic (
        .pc(pc), .imm(imm), .alu_result(alu_result),
        .branch_taken(branch_taken), .jal(jal), .jalr(jalr),
        .pc_plus4(pc_plus4), .pc_next(pc_next)
    );

    // ---------------- memory ----------------
    dmem #(.DEPTH(DMEM_DEPTH)) u_dmem (
        .clk(clk), .mem_read(mem_read), .mem_write(mem_write),
        .funct3(funct3), .addr(alu_result), .wdata(rs2_data), .rdata(dmem_rdata)
    );

    // ---------------- write-back ----------------
    assign wb_data = (wb_sel == 2'd1) ? dmem_rdata :
                     (wb_sel == 2'd2) ? pc_plus4   : alu_result;

endmodule