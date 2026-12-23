module patch_gen #(
    parameter I = 8,
    parameter K = 4,
    parameter D = 8,
    parameter S = 1
)(
    input  wire                 clk,
    input  wire                 rst_n,

    
    input  wire                 we,
    input  wire [$clog2(I)-1:0] addr,
    input  wire signed [D-1:0]  din,

 
    input  wire [$clog2(I)-1:0] idx,
    output wire [K*D-1:0]       dout
);

   
    reg signed [D-1:0] mem [0:I-1];

    integer i;

    always @(posedge clk) begin

        if (!rst_n) begin

            for (i = 0; i < I; i = i + 1)
                mem[i] <= 0;

        end

        else if (we) begin

            mem[addr] <= din;

        end

    end

   
    genvar k;

    generate

        for (k = 0; k < K; k = k + 1) begin : ext

            assign dout[k*D +: D] = mem[idx*S + k];

        end

    endgenerate

endmodule