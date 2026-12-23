module systolic_array_4x4 #(
    parameter n = 4,
    parameter dw = 8,
    parameter accw = 24
)(
    input wire clk,
    input wire rst_n,

    input wire load,
    input wire [n*dw-1:0] wrow,

    input wire en,
    input wire clr,

    input wire [n*dw-1:0] arow,

    output wire [n*n*accw-1:0] out,
    output reg valid
);

   

    reg signed [7:0] wgt_mem [0:3][0:3];

    reg [1:0] cnt;

    always @(posedge clk) begin

        if (!rst_n || clr)
            cnt <= 0;

        else if (load) begin

            wgt_mem[cnt][0] <= $signed(wrow[0  +: 8]);
            wgt_mem[cnt][1] <= $signed(wrow[8  +: 8]);
            wgt_mem[cnt][2] <= $signed(wrow[16 +: 8]);
            wgt_mem[cnt][3] <= $signed(wrow[24 +: 8]);

            cnt <= cnt + 1'b1;

        end

    end

    

    wire signed [7:0] a0 = $signed(arow[0 +: 8]);

    reg signed [7:0] a1_r;

    always @(posedge clk) begin

        if (!rst_n || clr)
            a1_r <= 0;

        else
            a1_r <= $signed(arow[8 +: 8]);

    end

    reg signed [7:0] a2_r0, a2_r1;

    always @(posedge clk) begin

        if (!rst_n || clr) begin
            a2_r0 <= 0;
            a2_r1 <= 0;
        end

        else begin
            a2_r0 <= $signed(arow[16 +: 8]);
            a2_r1 <= a2_r0;
        end

    end

    reg signed [7:0] a3_r0, a3_r1, a3_r2;

    always @(posedge clk) begin

        if (!rst_n || clr) begin
            a3_r0 <= 0;
            a3_r1 <= 0;
            a3_r2 <= 0;
        end

        else begin
            a3_r0 <= $signed(arow[24 +: 8]);
            a3_r1 <= a3_r0;
            a3_r2 <= a3_r1;
        end

    end

    wire signed [7:0] a1 = a1_r;
    wire signed [7:0] a2 = a2_r1;
    wire signed [7:0] a3 = a3_r2;

    
    reg [1:0] k0;

    always @(posedge clk) begin

        if (!rst_n || clr)
            k0 <= 0;

        else if (en)
            k0 <= k0 + 1'b1;

    end

    reg [1:0] k1, k2a, k2b, k3a, k3b, k3c;

    always @(posedge clk) begin

        if (!rst_n || clr) begin

            k1  <= 0;

            k2a <= 0;
            k2b <= 0;

            k3a <= 0;
            k3b <= 0;
            k3c <= 0;

        end

        else begin

            k1  <= k0;

            k2a <= k0;
            k2b <= k2a;

            k3a <= k0;
            k3b <= k3a;
            k3c <= k3b;

        end

    end

    //========================================================
    // DELAYED ENABLES
    //========================================================

    reg en1, en2, en3;

    always @(posedge clk) begin

        if (!rst_n || clr) begin

            en1 <= 0;
            en2 <= 0;
            en3 <= 0;

        end

        else begin

            en1 <= en;
            en2 <= en1;
            en3 <= en2;

        end

    end

   

    reg [2:0] cnt0, cnt1, cnt2, cnt3;

    always @(posedge clk) begin

        if (!rst_n || clr) begin

            cnt0 <= 0;
            cnt1 <= 0;
            cnt2 <= 0;
            cnt3 <= 0;

        end

        else begin

            if (en  && cnt0 < n)
                cnt0 <= cnt0 + 1'b1;

            if (en1 && cnt1 < n)
                cnt1 <= cnt1 + 1'b1;

            if (en2 && cnt2 < n)
                cnt2 <= cnt2 + 1'b1;

            if (en3 && cnt3 < n)
                cnt3 <= cnt3 + 1'b1;

        end

    end

    

    wire accen0 = en  && (cnt0 < n);
    wire accen1 = en1 && (cnt1 < n);
    wire accen2 = en2 && (cnt2 < n);
    wire accen3 = en3 && (cnt3 < n);


    wire signed [15:0] p00 = a0 * wgt_mem[k0][0];
    wire signed [15:0] p01 = a0 * wgt_mem[k0][1];
    wire signed [15:0] p02 = a0 * wgt_mem[k0][2];
    wire signed [15:0] p03 = a0 * wgt_mem[k0][3];

    wire signed [15:0] p10 = a1 * wgt_mem[k1][0];
    wire signed [15:0] p11 = a1 * wgt_mem[k1][1];
    wire signed [15:0] p12 = a1 * wgt_mem[k1][2];
    wire signed [15:0] p13 = a1 * wgt_mem[k1][3];

    wire signed [15:0] p20 = a2 * wgt_mem[k2b][0];
    wire signed [15:0] p21 = a2 * wgt_mem[k2b][1];
    wire signed [15:0] p22 = a2 * wgt_mem[k2b][2];
    wire signed [15:0] p23 = a2 * wgt_mem[k2b][3];

    wire signed [15:0] p30 = a3 * wgt_mem[k3c][0];
    wire signed [15:0] p31 = a3 * wgt_mem[k3c][1];
    wire signed [15:0] p32 = a3 * wgt_mem[k3c][2];
    wire signed [15:0] p33 = a3 * wgt_mem[k3c][3];

   

    wire signed [23:0] e00 = {{8{p00[15]}}, p00};
    wire signed [23:0] e01 = {{8{p01[15]}}, p01};
    wire signed [23:0] e02 = {{8{p02[15]}}, p02};
    wire signed [23:0] e03 = {{8{p03[15]}}, p03};

    wire signed [23:0] e10 = {{8{p10[15]}}, p10};
    wire signed [23:0] e11 = {{8{p11[15]}}, p11};
    wire signed [23:0] e12 = {{8{p12[15]}}, p12};
    wire signed [23:0] e13 = {{8{p13[15]}}, p13};

    wire signed [23:0] e20 = {{8{p20[15]}}, p20};
    wire signed [23:0] e21 = {{8{p21[15]}}, p21};
    wire signed [23:0] e22 = {{8{p22[15]}}, p22};
    wire signed [23:0] e23 = {{8{p23[15]}}, p23};

    wire signed [23:0] e30 = {{8{p30[15]}}, p30};
    wire signed [23:0] e31 = {{8{p31[15]}}, p31};
    wire signed [23:0] e32 = {{8{p32[15]}}, p32};
    wire signed [23:0] e33 = {{8{p33[15]}}, p33};


    reg signed [23:0] acc [0:3][0:3];

    always @(posedge clk) begin

        if (!rst_n || clr) begin

            acc[0][0] <= 0;
            acc[0][1] <= 0;
            acc[0][2] <= 0;
            acc[0][3] <= 0;

        end

        else if (accen0) begin

            acc[0][0] <= acc[0][0] + e00;
            acc[0][1] <= acc[0][1] + e01;
            acc[0][2] <= acc[0][2] + e02;
            acc[0][3] <= acc[0][3] + e03;

        end

    end

    always @(posedge clk) begin

        if (!rst_n || clr) begin

            acc[1][0] <= 0;
            acc[1][1] <= 0;
            acc[1][2] <= 0;
            acc[1][3] <= 0;

        end

        else if (accen1) begin

            acc[1][0] <= acc[1][0] + e10;
            acc[1][1] <= acc[1][1] + e11;
            acc[1][2] <= acc[1][2] + e12;
            acc[1][3] <= acc[1][3] + e13;

        end

    end

    always @(posedge clk) begin

        if (!rst_n || clr) begin

            acc[2][0] <= 0;
            acc[2][1] <= 0;
            acc[2][2] <= 0;
            acc[2][3] <= 0;

        end

        else if (accen2) begin

            acc[2][0] <= acc[2][0] + e20;
            acc[2][1] <= acc[2][1] + e21;
            acc[2][2] <= acc[2][2] + e22;
            acc[2][3] <= acc[2][3] + e23;

        end

    end

    always @(posedge clk) begin

        if (!rst_n || clr) begin

            acc[3][0] <= 0;
            acc[3][1] <= 0;
            acc[3][2] <= 0;
            acc[3][3] <= 0;

        end

        else if (accen3) begin

            acc[3][0] <= acc[3][0] + e30;
            acc[3][1] <= acc[3][1] + e31;
            acc[3][2] <= acc[3][2] + e32;
            acc[3][3] <= acc[3][3] + e33;

        end

    end

    

    genvar i, j;

    generate

        for (i = 0; i < n; i = i + 1) begin : out_r

            for (j = 0; j < n; j = j + 1) begin : out_c

                assign out[(i*n+j)*accw +: accw] = acc[i][j];

            end

        end

    endgenerate


    always @(posedge clk) begin

        if (!rst_n || clr)
            valid <= 0;

        else
            valid <= (cnt3 == n-1 && accen3) ? 1'b1 : 1'b0;

    end

endmodule