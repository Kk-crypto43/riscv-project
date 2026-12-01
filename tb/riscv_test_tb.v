`timescale 1ns/1ps

module riscv_test_tb;
    reg clk = 0;
    reg rst = 1;

    reg [8*512-1:0] imem_file;
    reg [8*512-1:0] dmem_file;
    reg [31:0]      tohost;
    integer         cycles = 0;

    core #(.IMEM_DEPTH(4096), .DMEM_DEPTH(1024), .HEXFILE("")) dut (
        .clk(clk), .rst(rst)
    );

    always #5 clk = ~clk;

    initial begin
        if (!$value$plusargs("imem=%s", imem_file)) begin
            $display("RESULT: ERROR no +imem= given");
            $finish;
        end
        #1;
        $readmemh(imem_file, dut.u_imem.mem);
        if ($value$plusargs("dmem=%s", dmem_file))
            $readmemh(dmem_file, dut.u_dmem.mem);
        repeat (2) @(posedge clk);
        @(negedge clk) rst = 0;
    end

    always @(posedge clk) begin
        if (!rst) begin
            cycles = cycles + 1;
            if (dut.mem_write && dut.alu_result == 32'h20000000) begin
                tohost = dut.rs2_data;
                if (tohost == 32'd1) $display("RESULT: PASS");
                else                 $display("RESULT: FAIL at test case %0d", tohost >> 1);
                $finish;
            end
            if (cycles > 100000) begin
                $display("RESULT: TIMEOUT");
                $finish;
            end
        end
    end
endmodule
