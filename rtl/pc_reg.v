module pc_reg (
    input  wire        clk,
    input  wire        rst,
    input  wire [31:0] pc_next,
    output reg  [31:0] pc
);
    always @(posedge clk) begin
        if (rst) pc <= 32'd0;       // code starts at address 0
        else     pc <= pc_next;
    end
endmodule