`timescale 1ns/1ps

module imem_tb;
    reg  [31:0] addr;
    wire [31:0] instr;
    integer     errors = 0;

    imem #(.DEPTH(64), .HEXFILE("sw/test.hex")) dut (.addr(addr), .instr(instr));

    task check(input [31:0] a, input [31:0] expected, input [255:0] name);
        begin
            addr = a; #1;
            if (instr !== expected) begin
                $display("FAIL %0s: got=%h expected=%h", name, instr, expected);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        check(32'd0,  32'h00500093, "word 0");
        check(32'd4,  32'h00a00113, "word 1");
        check(32'd8,  32'h002081b3, "word 2");
        check(32'd12, 32'h00000013, "unused word is NOP");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TESTS FAILED", errors);
        $finish;
    end
endmodule