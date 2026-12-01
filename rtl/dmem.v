module dmem #(
    parameter DEPTH = 1024                    // number of 32-bit words
)(
    input  wire        clk,
    input  wire        mem_read,
    input  wire        mem_write,
    input  wire [2:0]  funct3,                // 000 byte, 001 half, 010 word, 100 lbu, 101 lhu
    input  wire [31:0] addr,
    input  wire [31:0] wdata,
    output reg  [31:0] rdata
);
    localparam AW = $clog2(DEPTH);

    reg [31:0] mem [0:DEPTH-1];
    integer i;
    initial for (i = 0; i < DEPTH; i = i + 1) mem[i] = 32'd0;

    wire [AW-1:0] widx = addr[AW+1:2];
    wire [1:0]    off  = addr[1:0];

    // ---------- write: merge the new byte/half into the existing word ----------
    reg [31:0] wword;
    always @(*) begin
        wword = mem[widx];
        case (funct3[1:0])
            2'b00: case (off)                                  // SB
                       2'd0: wword[7:0]   = wdata[7:0];
                       2'd1: wword[15:8]  = wdata[7:0];
                       2'd2: wword[23:16] = wdata[7:0];
                       2'd3: wword[31:24] = wdata[7:0];
                   endcase
            2'b01: if (off[1]) wword[31:16] = wdata[15:0];     // SH
                   else        wword[15:0]  = wdata[15:0];
            default: wword = wdata;                            // SW
        endcase
    end

    always @(posedge clk) begin
        if (mem_write) mem[widx] <= wword;
    end

    // ---------- read: pick the byte/half and sign- or zero-extend ----------
    wire [31:0] rword = mem[widx];
    wire [7:0]  rbyte = rword[{off, 3'b000} +: 8];
    wire [15:0] rhalf = rword[{off[1], 4'b0000} +: 16];

    always @(*) begin
        rdata = 32'd0;
        if (mem_read) begin
            case (funct3)
                3'b000: rdata = {{24{rbyte[7]}},  rbyte};      // LB
                3'b001: rdata = {{16{rhalf[15]}}, rhalf};      // LH
                3'b010: rdata = rword;                         // LW
                3'b100: rdata = {24'b0, rbyte};                // LBU
                3'b101: rdata = {16'b0, rhalf};                // LHU
                default: rdata = 32'd0;
            endcase
        end
    end
endmodule