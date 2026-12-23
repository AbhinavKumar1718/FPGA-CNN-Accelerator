module cnn_layer #(
    parameter k  = 4,
    parameter l  = 8,
    parameter dw = 8,
    parameter aw = 24
)(
    input wire clk,
    input wire rst_n,

 
    input wire we,
    input wire ws,
    input wire [1:0] wrow,
    input wire [1:0] wcol,
    input wire signed [dw-1:0] wd,
    input wire [$clog2(l)-1:0] wa,

    
    input wire start,
    output wire done,

    
    input wire rd_en,
    input wire [1:0] rd_filter,
    input wire [$clog2(l-k+1)-1:0] rd_pos,
    output reg signed [aw-1:0] rd_data
);

    localparam np = l-k+1;
    localparam dl = k+2;

    
    reg signed [dw-1:0] w [0:k-1][0:k-1];

    
    reg [$clog2(l)-1:0] pi;
    wire [k*dw-1:0] pd;

    integer r, c;

    
    always @(posedge clk) begin
        if (!rst_n) begin
            for (r = 0; r < k; r = r + 1)
                for (c = 0; c < k; c = c + 1)
                    w[r][c] <= 0;
        end
        else if (we && ws) begin
            w[wrow][wcol] <= wd;
        end
    end

    
    patch_gen #(
        .I(l),
        .K(k),
        .D(dw),
        .S(1)
    ) u_patch (
        .clk(clk),
        .rst_n(rst_n),
        .we(we & ~ws),
        .addr(wa),
        .din(wd),
        .idx(pi),
        .dout(pd)
    );

   
    reg lw, en, clr;
    reg [k*dw-1:0] wr;
    reg [k*dw-1:0] ar;

    wire [k*k*aw-1:0] y;
    wire yv;

    systolic_array_4x4 #(
        .n(k),
        .dw(dw),
        .accw(aw)
    ) u_array (
        .clk(clk),
        .rst_n(rst_n),
        .load(lw),
        .wrow(wr),
        .en(en),
        .clr(clr),
        .arow(ar),
        .out(y),
        .valid(yv)
    );

    
    reg cap;
    wire rv;
    wire [k*k*aw-1:0] ry;

    relu_unit #(
        .N(k),
        .AW(aw)
    ) u_relu (
        .clk(clk),
        .rst_n(rst_n),
        .vin(cap),
        .din(y),
        .vout(rv),
        .dout(ry)
    );

    
    reg signed [aw-1:0] om [0:k-1][0:np-1];

   
    localparam IDLE  = 3'd0,
               LOAD  = 3'd1,
               CLEAR = 3'd2,
               COMP  = 3'd3,
               DRAIN = 3'd4,
               CAP   = 3'd5,
               DONE  = 3'd6,
               WAIT  = 3'd7;

    reg [2:0] st;

    reg [$clog2(k+1)-1:0] ph;
    reg [$clog2(np+1)-1:0] pidx;
    reg [$clog2(dl+1)-1:0] dc;

    reg [2:0] cp;
    reg [2:0] cpd;

    reg dn;

    assign done = dn;

    integer i, j;

   
    always @(*) begin
        lw = 1'b0;
        wr = {(k*dw){1'b0}};

        if (st == LOAD) begin
            lw = 1'b1;

            

            wr = {
                w[ph][3],
                w[ph][2],
                w[ph][1],
                w[ph][0]
            };
        end
    end

    

    always @(*) begin
        en = 1'b0;
        ar = {(k*dw){1'b0}};

        if (st == COMP) begin
            en = 1'b1;

            
            ar[0 +: dw] = pd[ph*dw +: dw];
        end
    end

   

    always @(posedge clk) begin

        if (!rst_n) begin
            st   <= IDLE;
            ph   <= 0;
            pi   <= 0;
            pidx <= 0;
            dc   <= 0;

            clr  <= 0;
            cap  <= 0;

            cp   <= 0;
            cpd  <= 0;

            dn   <= 0;

            for (i = 0; i < k; i = i + 1)
                for (j = 0; j < np; j = j + 1)
                    om[i][j] <= 0;
        end

        else begin

            clr <= 1'b0;
            cap <= 1'b0;
            dn  <= 1'b0;

            
            cpd <= cp;

            if (rv) begin
                for (i = 0; i < k; i = i + 1)
                    om[i][cpd] <=
                        $signed(ry[i*aw +: aw]);
            end

            case (st)

               
                IDLE: begin
                    ph   <= 0;
                    pidx <= 0;
                    pi   <= 0;
                    dc   <= 0;

                    if (start)
                        st <= LOAD;
                end

                
                LOAD: begin

                    if (ph == k-1) begin
                        ph <= 0;
                        st <= CLEAR;
                    end
                    else begin
                        ph <= ph + 1'b1;
                    end

                end

                
                CLEAR: begin

                    clr <= 1'b1;
                    ph  <= 0;

                    

                    st <= WAIT;

                end

                
                WAIT: begin

                    
                    st <= COMP;

                end

                
                COMP: begin

                    if (ph == k-1) begin
                        ph <= 0;
                        dc <= 0;
                        st <= DRAIN;
                    end
                    else begin
                        ph <= ph + 1'b1;
                    end

                end

                
                DRAIN: begin

                    if (dc == dl-1) begin
                        dc <= 0;
                        st <= CAP;
                    end
                    else begin
                        dc <= dc + 1'b1;
                    end

                end

                
                CAP: begin

                    cap <= 1'b1;
                    cp  <= pidx[2:0];

                    if (pidx == np-1) begin
                        st <= DONE;
                    end
                    else begin
                        pidx <= pidx + 1'b1;
                        pi   <= pi + 1'b1;

                        st <= CLEAR;
                    end

                end

               
                DONE: begin

                    dn <= 1'b1;
                    st <= IDLE;

                end

                
                default: begin
                    st <= IDLE;
                end

            endcase

        end
    end

   

    always @(posedge clk) begin

        if (!rst_n)
            rd_data <= 0;

        else if (rd_en)
            rd_data <= om[rd_filter][rd_pos];

    end

endmodule