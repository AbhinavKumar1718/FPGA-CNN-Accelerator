module relu_unit #(
    parameter N  = 4,
    parameter AW = 24
)(
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire                  vin,
    input  wire [N*N*AW-1:0]     din,

    output reg                   vout,
    output reg  [N*N*AW-1:0]     dout
);

    integer j;

   
    always @(posedge clk) begin

        if (!rst_n) begin

            vout <= 1'b0;
            dout <= {(N*N*AW){1'b0}};

        end

        else begin

            vout <= vin;

            if (vin) begin

                for (j = 0; j < N*N; j = j + 1) begin

                    if (din[(j+1)*AW-1])
                        dout[j*AW +: AW] <= {AW{1'b0}};

                    else
                        dout[j*AW +: AW] <= din[j*AW +: AW];

                end

            end

        end

    end

endmodule