`timescale 1ns/1ps

module immgen_tb;
    reg  [31:0] instr;
    wire [31:0] imm;
    integer     errors = 0;

    immgen dut (.instr(instr), .imm(imm));

    task check(input [31:0] i, input [31:0] expected, input [255:0] name);
        begin
            instr = i; #1;
            if (imm !== expected) begin
                $display("FAIL %0s: instr=%h got=%h expected=%h", name, i, imm, expected);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        check(32'h00500093, 32'h00000005, "addi x1,x0,5");
        check(32'hFFF00093, 32'hFFFFFFFF, "addi x1,x0,-1");
        check(32'h0080A103, 32'h00000008, "lw x2,8(x1)");
        check(32'h00408067, 32'h00000004, "jalr x0,4(x1)");
        check(32'h0020A423, 32'h00000008, "sw x2,8(x1)");
        check(32'hFE20AE23, 32'hFFFFFFFC, "sw x2,-4(x1)");
        check(32'h00208463, 32'h00000008, "beq x1,x2,8");
        check(32'hFE208CE3, 32'hFFFFFFF8, "beq x1,x2,-8");
        check(32'h123450B7, 32'h12345000, "lui x1,0x12345");
        check(32'hFFFFF097, 32'hFFFFF000, "auipc x1,0xFFFFF");
        check(32'h001000EF, 32'h00000800, "jal x1,2048");
        check(32'hFFDFF06F, 32'hFFFFFFFC, "jal x0,-4");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TESTS FAILED", errors);
        $finish;
    end
endmodule