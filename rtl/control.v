module control (
    input  wire [6:0] opcode,
    input  wire [2:0] funct3,
    input  wire       funct7_5,     // instr[30]
    output reg        reg_write,    // write result to register file
    output reg        alu_src_b,    // 0 = rs2, 1 = immediate
    output reg  [1:0] alu_src_a,    // 0 = rs1, 1 = PC, 2 = zero
    output reg        mem_read,
    output reg        mem_write,
    output reg  [1:0] wb_sel,       // 0 = ALU, 1 = memory, 2 = PC+4
    output reg        branch,
    output reg        jal,
    output reg        jalr,
    output reg  [3:0] alu_ctrl
);

    // must match alu.v
    localparam ALU_ADD  = 4'd0;
    localparam ALU_SUB  = 4'd1;
    localparam ALU_SLL  = 4'd2;
    localparam ALU_SLT  = 4'd3;
    localparam ALU_SLTU = 4'd4;
    localparam ALU_XOR  = 4'd5;
    localparam ALU_SRL  = 4'd6;
    localparam ALU_SRA  = 4'd7;
    localparam ALU_OR   = 4'd8;
    localparam ALU_AND  = 4'd9;

    localparam OP_RTYPE  = 7'b0110011;
    localparam OP_ITYPE  = 7'b0010011;
    localparam OP_LOAD   = 7'b0000011;
    localparam OP_STORE  = 7'b0100011;
    localparam OP_BRANCH = 7'b1100011;
    localparam OP_LUI    = 7'b0110111;
    localparam OP_AUIPC  = 7'b0010111;
    localparam OP_JAL    = 7'b1101111;
    localparam OP_JALR   = 7'b1100111;

    // ALU operation for R-type and I-type, decoded from funct3
    reg [3:0] alu_dec;
    always @(*) begin
        case (funct3)
            3'b000: alu_dec = (opcode == OP_RTYPE && funct7_5) ? ALU_SUB : ALU_ADD;
            3'b001: alu_dec = ALU_SLL;
            3'b010: alu_dec = ALU_SLT;
            3'b011: alu_dec = ALU_SLTU;
            3'b100: alu_dec = ALU_XOR;
            3'b101: alu_dec = funct7_5 ? ALU_SRA : ALU_SRL;
            3'b110: alu_dec = ALU_OR;
            3'b111: alu_dec = ALU_AND;
            default: alu_dec = ALU_ADD;
        endcase
    end

    always @(*) begin
        // safe defaults (a harmless NOP)
        reg_write = 1'b0;
        alu_src_b = 1'b0;
        alu_src_a = 2'd0;
        mem_read  = 1'b0;
        mem_write = 1'b0;
        wb_sel    = 2'd0;
        branch    = 1'b0;
        jal       = 1'b0;
        jalr      = 1'b0;
        alu_ctrl  = ALU_ADD;

        case (opcode)
            OP_RTYPE: begin
                reg_write = 1'b1;
                alu_ctrl  = alu_dec;
            end
            OP_ITYPE: begin
                reg_write = 1'b1;
                alu_src_b = 1'b1;
                alu_ctrl  = alu_dec;
            end
            OP_LOAD: begin
                reg_write = 1'b1;
                alu_src_b = 1'b1;
                mem_read  = 1'b1;
                wb_sel    = 2'd1;
            end
            OP_STORE: begin
                alu_src_b = 1'b1;
                mem_write = 1'b1;
            end
            OP_BRANCH: begin
                branch   = 1'b1;
                alu_ctrl = ALU_SUB;
            end
            OP_LUI: begin
                reg_write = 1'b1;
                alu_src_b = 1'b1;
                alu_src_a = 2'd2;      // 0 + imm
            end
            OP_AUIPC: begin
                reg_write = 1'b1;
                alu_src_b = 1'b1;
                alu_src_a = 2'd1;      // PC + imm
            end
            OP_JAL: begin
                reg_write = 1'b1;
                wb_sel    = 2'd2;      // rd = PC + 4
                jal       = 1'b1;
            end
            OP_JALR: begin
                reg_write = 1'b1;
                alu_src_b = 1'b1;      // target = rs1 + imm
                wb_sel    = 2'd2;
                jalr      = 1'b1;
            end
            default: ;
        endcase
    end

endmodule