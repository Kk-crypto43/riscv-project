`timescale 1ns/1ps

module dmem_tb;
    reg         clk = 0;
    reg         mem_read, mem_write;
    reg  [2:0]  funct3;
    reg  [31:0] addr, wdata;
    wire [31:0] rdata;
    integer     errors = 0;

    dmem #(.DEPTH(256)) dut (.clk(clk), .mem_read(mem_read), .mem_write(mem_write),
                             .funct3(funct3), .addr(addr), .wdata(wdata), .rdata(rdata));

    always #5 clk = ~clk;

    task store(input [2:0] f3, input [31:0] a, input [31:0] d);
        begin
            @(negedge clk);
            mem_write = 1; mem_read = 0; funct3 = f3; addr = a; wdata = d;
            @(negedge clk);
            mem_write = 0;
        end
    endtask

    task load_check(input [2:0] f3, input [31:0] a, input [31:0] expected, input [255:0] name);
        begin
            mem_read = 1; mem_write = 0; funct3 = f3; addr = a; #1;
            if (rdata !== expected) begin
                $display("FAIL %0s: got=%h expected=%h", name, rdata, expected);
                errors = errors + 1;
            end
            mem_read = 0;
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, dmem_tb);
        mem_read = 0; mem_write = 0; funct3 = 0; addr = 0; wdata = 0;

        load_check(3'b010, 32'h40, 32'd0, "memory starts at zero");

        // word store, then every kind of load from it
        store(3'b010, 32'h10, 32'h8899AABB);
        load_check(3'b010, 32'h10, 32'h8899AABB, "lw");
        load_check(3'b000, 32'h10, 32'hFFFFFFBB, "lb  byte0 sign-ext");
        load_check(3'b100, 32'h10, 32'h000000BB, "lbu byte0");
        load_check(3'b000, 32'h13, 32'hFFFFFF88, "lb  byte3 sign-ext");
        load_check(3'b100, 32'h13, 32'h00000088, "lbu byte3");
        load_check(3'b001, 32'h10, 32'hFFFFAABB, "lh  low half sign-ext");
        load_check(3'b101, 32'h10, 32'h0000AABB, "lhu low half");
        load_check(3'b001, 32'h12, 32'hFFFF8899, "lh  high half sign-ext");
        load_check(3'b101, 32'h12, 32'h00008899, "lhu high half");

        // byte store must change only its own byte
        store(3'b000, 32'h11, 32'hFFFFFF5A);               // upper bits of wdata must be ignored
        load_check(3'b010, 32'h10, 32'h88995ABB, "sb at offset 1");

        // halfword store must change only its own half
        store(3'b001, 32'h12, 32'hFFFF1234);
        load_check(3'b010, 32'h10, 32'h12345ABB, "sh at offset 2");

        // neighbouring word untouched
        load_check(3'b010, 32'h14, 32'd0, "neighbour word untouched");

        // read disabled returns zero
        mem_read = 0; funct3 = 3'b010; addr = 32'h10; #1;
        if (rdata !== 32'd0) begin
            $display("FAIL: rdata should be 0 when mem_read=0");
            errors = errors + 1;
        end

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TESTS FAILED", errors);
        $finish;
    end
endmodule