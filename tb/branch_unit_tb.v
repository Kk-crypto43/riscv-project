`timescale 1ns/1ps

module branch_unit_tb;
    reg  [31:0] a, b;
    reg  [2:0]  funct3;
    reg         branch;
    wire        taken;
    integer     errors = 0;

    branch_unit dut (.a(a), .b(b), .funct3(funct3), .branch(branch), .taken(taken));

    task check(input [2:0] f3, input [31:0] x, input [31:0] y,
               input br, input expected, input [255:0] name);
        begin
            funct3 = f3; a = x; b = y; branch = br; #1;
            if (taken !== expected) begin
                $display("FAIL %0s: a=%h b=%h got=%b expected=%b", name, x, y, taken, expected);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        check(3'b000, 32'd5, 32'd5, 1, 1, "beq equal");
        check(3'b000, 32'd5, 32'd6, 1, 0, "beq not equal");
        check(3'b001, 32'd5, 32'd6, 1, 1, "bne different");
        check(3'b001, 32'd5, 32'd5, 1, 0, "bne same");
        check(3'b100, 32'hFFFFFFFF, 32'd1, 1, 1, "blt -1 < 1");
        check(3'b100, 32'd1, 32'hFFFFFFFF, 1, 0, "blt 1 < -1 false");
        check(3'b100, 32'd3, 32'd3, 1, 0, "blt equal false");
        check(3'b101, 32'd1, 32'hFFFFFFFF, 1, 1, "bge 1 >= -1");
        check(3'b101, 32'hFFFFFFFF, 32'd1, 1, 0, "bge -1 >= 1 false");
        check(3'b101, 32'd3, 32'd3, 1, 1, "bge equal true");
        check(3'b110, 32'd1, 32'hFFFFFFFF, 1, 1, "bltu 1 < big");
        check(3'b110, 32'hFFFFFFFF, 32'd1, 1, 0, "bltu big < 1 false");
        check(3'b111, 32'hFFFFFFFF, 32'd1, 1, 1, "bgeu big >= 1");
        check(3'b111, 32'd1, 32'hFFFFFFFF, 1, 0, "bgeu 1 >= big false");
        check(3'b000, 32'd5, 32'd5, 0, 0, "branch=0 never taken");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TESTS FAILED", errors);
        $finish;
    end
endmodule