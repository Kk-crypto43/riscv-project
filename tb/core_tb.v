`timescale 1ns/1ps

module core_tb;
    reg  clk = 0;
    reg  rst = 1;
    integer errors = 0;

    core #(.IMEM_DEPTH(256), .DMEM_DEPTH(256), .HEXFILE("sw/prog1.hex")) dut (
        .clk(clk), .rst(rst)
    );

    always #5 clk = ~clk;

    task check(input [31:0] got, input [31:0] expected, input [255:0] name);
        begin
            if (got !== expected) begin
                $display("FAIL %0s: got=%h expected=%h", name, got, expected);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, core_tb);

        repeat (2) @(posedge clk);
        @(negedge clk) rst = 0;

        repeat (100) @(posedge clk);     // program needs ~40 cycles, then spins on jal
        #1;

        check(dut.u_regfile.regs[0], 32'd0,  "x0 is zero");
        check(dut.u_regfile.regs[1], 32'd55, "x1 = sum");
        check(dut.u_regfile.regs[2], 32'd11, "x2 = 11");
        check(dut.u_regfile.regs[3], 32'd11, "x3 = 11");
        check(dut.u_regfile.regs[4], 32'd55, "x4 = loaded value");
        check(dut.u_dmem.mem[0],     32'd55, "dmem[0] = 55");
        check(dut.pc,                32'd32, "pc stuck at halt loop");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TESTS FAILED", errors);
        $finish;
    end
endmodule