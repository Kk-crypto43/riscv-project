`timescale 1ns/1ps

module control_tb;
    reg  [6:0] opcode;
    reg  [2:0] funct3;
    reg        funct7_5;
    wire       reg_write, alu_src_b, mem_read, mem_write, branch, jal, jalr;
    wire [1:0] alu_src_a, wb_sel;
    wire [3:0] alu_ctrl;
    integer    errors = 0;

    control dut (.opcode(opcode), .funct3(funct3), .funct7_5(funct7_5),
                 .reg_write(reg_write), .alu_src_b(alu_src_b), .alu_src_a(alu_src_a),
                 .mem_read(mem_read), .mem_write(mem_write), .wb_sel(wb_sel),
                 .branch(branch), .jal(jal), .jalr(jalr), .alu_ctrl(alu_ctrl));

    // order: reg_write, alu_src_b, alu_src_a(2), mem_read, mem_write,
    //        wb_sel(2), branch, jal, jalr, alu_ctrl(4)  = 15 bits
    wire [14:0] outs = {reg_write, alu_src_b, alu_src_a, mem_read, mem_write,
                        wb_sel, branch, jal, jalr, alu_ctrl};

    task check(input [6:0] op, input [2:0] f3, input f7,
               input [14:0] expected, input [255:0] name);
        begin
            opcode = op; funct3 = f3; funct7_5 = f7; #1;
            if (outs !== expected) begin
                $display("FAIL %0s: got=%b expected=%b", name, outs, expected);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        // R-type
        check(7'b0110011, 3'b000, 0, 15'b1_0_00_0_0_00_0_0_0_0000, "add");
        check(7'b0110011, 3'b000, 1, 15'b1_0_00_0_0_00_0_0_0_0001, "sub");
        check(7'b0110011, 3'b001, 0, 15'b1_0_00_0_0_00_0_0_0_0010, "sll");
        check(7'b0110011, 3'b010, 0, 15'b1_0_00_0_0_00_0_0_0_0011, "slt");
        check(7'b0110011, 3'b011, 0, 15'b1_0_00_0_0_00_0_0_0_0100, "sltu");
        check(7'b0110011, 3'b100, 0, 15'b1_0_00_0_0_00_0_0_0_0101, "xor");
        check(7'b0110011, 3'b101, 0, 15'b1_0_00_0_0_00_0_0_0_0110, "srl");
        check(7'b0110011, 3'b101, 1, 15'b1_0_00_0_0_00_0_0_0_0111, "sra");
        check(7'b0110011, 3'b110, 0, 15'b1_0_00_0_0_00_0_0_0_1000, "or");
        check(7'b0110011, 3'b111, 0, 15'b1_0_00_0_0_00_0_0_0_1001, "and");

        // I-type ALU
        check(7'b0010011, 3'b000, 0, 15'b1_1_00_0_0_00_0_0_0_0000, "addi");
        check(7'b0010011, 3'b000, 1, 15'b1_1_00_0_0_00_0_0_0_0000, "addi neg imm (bit30=1) must stay ADD");
        check(7'b0010011, 3'b010, 0, 15'b1_1_00_0_0_00_0_0_0_0011, "slti");
        check(7'b0010011, 3'b011, 0, 15'b1_1_00_0_0_00_0_0_0_0100, "sltiu");
        check(7'b0010011, 3'b100, 0, 15'b1_1_00_0_0_00_0_0_0_0101, "xori");
        check(7'b0010011, 3'b110, 0, 15'b1_1_00_0_0_00_0_0_0_1000, "ori");
        check(7'b0010011, 3'b111, 0, 15'b1_1_00_0_0_00_0_0_0_1001, "andi");
        check(7'b0010011, 3'b001, 0, 15'b1_1_00_0_0_00_0_0_0_0010, "slli");
        check(7'b0010011, 3'b101, 0, 15'b1_1_00_0_0_00_0_0_0_0110, "srli");
        check(7'b0010011, 3'b101, 1, 15'b1_1_00_0_0_00_0_0_0_0111, "srai");

        // memory, branch, upper-immediate, jumps
        check(7'b0000011, 3'b010, 0, 15'b1_1_00_1_0_01_0_0_0_0000, "lw");
        check(7'b0100011, 3'b010, 0, 15'b0_1_00_0_1_00_0_0_0_0000, "sw");
        check(7'b1100011, 3'b000, 0, 15'b0_0_00_0_0_00_1_0_0_0001, "beq");
        check(7'b0110111, 3'b000, 0, 15'b1_1_10_0_0_00_0_0_0_0000, "lui");
        check(7'b0010111, 3'b000, 0, 15'b1_1_01_0_0_00_0_0_0_0000, "auipc");
        check(7'b1101111, 3'b000, 0, 15'b1_0_00_0_0_10_0_1_0_0000, "jal");
        check(7'b1100111, 3'b000, 0, 15'b1_1_00_0_0_10_0_0_1_0000, "jalr");

        // unknown opcode must do nothing
        check(7'b0000000, 3'b000, 0, 15'b0_0_00_0_0_00_0_0_0_0000, "illegal opcode");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TESTS FAILED", errors);
        $finish;
    end
endmodule