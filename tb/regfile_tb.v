`timescale 1ns/1ps

module regfile_tb;
    reg         clk = 0;
    reg         we;
    reg  [4:0]  rs1, rs2, rd;
    reg  [31:0] wd;
    wire [31:0] rd1, rd2;
    integer     errors = 0;

    regfile dut (.clk(clk), .we(we), .rs1(rs1), .rs2(rs2),
                 .rd(rd), .wd(wd), .rd1(rd1), .rd2(rd2));

    always #5 clk = ~clk;

    task expect32(input [31:0] got, input [31:0] exp, input [255:0] name);
        begin
            if (got !== exp) begin
                $display("FAIL %0s: got=%h expected=%h", name, got, exp);
                errors = errors + 1;
            end
        end
    endtask

    task write_reg(input [4:0] r, input [31:0] v);
        begin
            @(negedge clk);
            we = 1; rd = r; wd = v;
            @(negedge clk);
            we = 0;
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, regfile_tb);
        we = 0; rs1 = 0; rs2 = 0; rd = 0; wd = 0;

        // basic write and read
        write_reg(5'd5, 32'hDEADBEEF);
        write_reg(5'd7, 32'h12345678);
        rs1 = 5'd5; rs2 = 5'd7; #1;
        expect32(rd1, 32'hDEADBEEF, "read x5");
        expect32(rd2, 32'h12345678, "read x7");

        // x0 is always zero
        write_reg(5'd0, 32'hFFFFFFFF);
        rs1 = 5'd0; #1;
        expect32(rd1, 32'd0, "x0 stays zero");

        // we = 0 must not write
        @(negedge clk);
        we = 0; rd = 5'd5; wd = 32'h0BADF00D;
        @(negedge clk);
        rs1 = 5'd5; #1;
        expect32(rd1, 32'hDEADBEEF, "no write when we=0");

        // both ports reading the same register
        rs1 = 5'd7; rs2 = 5'd7; #1;
        expect32(rd1, 32'h12345678, "same reg port1");
        expect32(rd2, 32'h12345678, "same reg port2");

        // write-through (read while writing)
        @(negedge clk);
        we = 1; rd = 5'd9; wd = 32'hCAFEBABE; rs1 = 5'd9; #1;
        expect32(rd1, 32'hCAFEBABE, "write-through");
        @(negedge clk);
        we = 0;

        // all 31 registers hold distinct values
        begin : fill
            integer k;
            for (k = 1; k < 32; k = k + 1) write_reg(k[4:0], k * 32'h01010101);
            for (k = 1; k < 32; k = k + 1) begin
                rs1 = k[4:0]; #1;
                expect32(rd1, k * 32'h01010101, "fill check");
            end
        end

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TESTS FAILED", errors);
        $finish;
    end
endmodule