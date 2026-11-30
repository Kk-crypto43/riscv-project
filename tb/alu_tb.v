`timescale 1ns/1ps

module alu_tb;
    reg  [31:0] a, b;
    reg  [3:0]  ctrl;
    wire [31:0] result;
    wire        zero;
    integer     errors = 0;

    alu dut (.a(a), .b(b), .alu_ctrl(ctrl), .result(result), .zero(zero));

    task check(input [3:0] c, input [31:0] x, input [31:0] y, input [31:0] expected);
        begin
            ctrl = c; a = x; b = y;
            #1;
            if (result !== expected) begin
                $display("FAIL: ctrl=%0d a=%h b=%h got=%h expected=%h",
                          c, x, y, result, expected);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, alu_tb);

        // ADD
        check(4'd0, 32'd5,        32'd3,        32'd8);
        check(4'd0, 32'hFFFFFFFF, 32'd1,        32'd0);          // overflow wraps
        // SUB
        check(4'd1, 32'd5,        32'd3,        32'd2);
        check(4'd1, 32'd3,        32'd5,        32'hFFFFFFFE);
        // SLL
        check(4'd2, 32'd1,        32'd4,        32'd16);
        // SLT (signed)
        check(4'd3, 32'hFFFFFFFF, 32'd1,        32'd1);          // -1 < 1
        check(4'd3, 32'd1,        32'hFFFFFFFF, 32'd0);          // 1 < -1 is false
        // SLTU (unsigned)
        check(4'd4, 32'hFFFFFFFF, 32'd1,        32'd0);          // big > 1
        check(4'd4, 32'd1,        32'hFFFFFFFF, 32'd1);
        // XOR
        check(4'd5, 32'hF0F0F0F0, 32'hFF00FF00, 32'h0FF00FF0);
        // SRL / SRA
        check(4'd6, 32'h80000000, 32'd4,        32'h08000000);
        check(4'd7, 32'h80000000, 32'd4,        32'hF8000000);
        // OR / AND
        check(4'd8, 32'h000000F0, 32'h0000000F, 32'h000000FF);
        check(4'd9, 32'h000000FF, 32'h0000000F, 32'h0000000F);

        // zero flag
        ctrl = 4'd1; a = 32'd7; b = 32'd7; #1;
        if (zero !== 1'b1) begin
            $display("FAIL: zero flag should be 1");
            errors = errors + 1;
        end

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TESTS FAILED", errors);
        $finish;
    end
endmodule