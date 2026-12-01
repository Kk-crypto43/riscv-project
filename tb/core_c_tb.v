`timescale 1ns/1ps

module core_c_tb;
    reg clk = 0, rst = 1;
    integer errors = 0;

    core #(.IMEM_DEPTH(1024), .DMEM_DEPTH(1024), .HEXFILE("sw/main.hex")) dut (
        .clk(clk), .rst(rst)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, core_c_tb);
        repeat (2) @(posedge clk);
        @(negedge clk) rst = 0;
        repeat (500) @(posedge clk);
        #1;

        if (dut.u_dmem.mem[0] !== 32'd55) begin
            $display("FAIL: result=%0d expected 55", dut.u_dmem.mem[0]);
            errors = errors + 1;
        end
        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TESTS FAILED", errors);
        $finish;
    end
endmodule