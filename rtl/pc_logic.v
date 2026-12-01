module pc_logic (
    input  wire [31:0] pc,
    input  wire [31:0] imm,
    input  wire [31:0] alu_result,     // rs1 + imm for JALR
    input  wire        branch_taken,
    input  wire        jal,
    input  wire        jalr,
    output wire [31:0] pc_plus4,
    output wire [31:0] pc_next
);
    assign pc_plus4 = pc + 32'd4;

    assign pc_next = jalr                    ? {alu_result[31:1], 1'b0} :   // JALR clears bit 0
                     (jal || branch_taken)   ? (pc + imm)               :
                                               pc_plus4;
endmodule