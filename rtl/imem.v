module imem #(
    parameter DEPTH   = 1024,
    parameter HEXFILE = "sw/prog.hex"
)(
    input  wire [31:0] addr,
    output wire [31:0] instr
);
    localparam AW = $clog2(DEPTH);

    reg [31:0] mem [0:DEPTH-1];
    integer i;

    initial begin
        for (i = 0; i < DEPTH; i = i + 1) mem[i] = 32'h00000013;
        if (HEXFILE != "") $readmemh(HEXFILE, mem);
    end

    assign instr = mem[addr[AW+1:2]];
endmodule
