`timescale 1ns/1ps

module pc_logic_tb;
    reg  [31:0] pc, imm, alu_result;
    reg         branch_taken, jal, jalr;
    wire [31:0] pc_plus4, pc_next;
    integer     errors = 0;

    pc_logic dut (.pc(pc), .imm(imm), .alu_result(alu_result),
                  .branch_taken(branch_taken), .jal(jal), .jalr(jalr),
                  .pc_plus4(pc_plus4), .pc_next(pc_next));

    task check(input [31:0] p, input [31:0] i, input [31:0] r,
               input bt, input j, input jr, input [31:0] expected, input [255:0] name);
        begin
            pc = p; imm = i; alu_result = r;
            branch_taken = bt; jal = j; jalr = jr; #1;
            if (pc_next !== expected) begin
                $display("FAIL %0s: got=%h expected=%h", name, pc_next, expected);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        check(32'h100, 32'd8,  32'd0,      0, 0, 0, 32'h104, "sequential");
        check(32'h100, 32'd8,  32'd0,      1, 0, 0, 32'h108, "branch taken forward");
        check(32'h100, 32'd8,  32'd0,      0, 0, 0, 32'h104, "branch not taken");
        check(32'h100, -32'sd8, 32'd0,     1, 0, 0, 32'hF8,  "branch taken backward");
        check(32'h100, 32'd2048, 32'd0,    0, 1, 0, 32'h900, "jal");
        check(32'h100, 32'd0,  32'h1005,   0, 0, 1, 32'h1004, "jalr clears bit 0");
        check(32'h100, 32'd0,  32'h2000,   1, 0, 1, 32'h2000, "jalr wins over branch");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TESTS FAILED", errors);
        $finish;
    end
endmodule