// Code your testbench here
// or browse Examples


`timescale 1ns/1ps

module tb_cnn_layer;

    

    parameter K  = 4;
    parameter L  = 8;
    parameter DW = 8;
    parameter AW = 24;

    parameter NP = L-K+1;

    

    reg clk;
    reg rst_n;

    reg we;
    reg ws;

    reg [1:0] wrow;
    reg [1:0] wcol;

    reg signed [DW-1:0] wd;
    reg [$clog2(L)-1:0] wa;

    reg start;
    wire done;

    reg rd_en;
    reg [1:0] rd_filter;
    reg [$clog2(NP)-1:0] rd_pos;

    wire signed [AW-1:0] rd_data;

   

    cnn_layer #(
        .k(K),
        .l(L),
        .dw(DW),
        .aw(AW)
    ) DUT (
        .clk(clk),
        .rst_n(rst_n),

        .we(we),
        .ws(ws),
        .wrow(wrow),
        .wcol(wcol),
        .wd(wd),
        .wa(wa),

        .start(start),
        .done(done),

        .rd_en(rd_en),
        .rd_filter(rd_filter),
        .rd_pos(rd_pos),
        .rd_data(rd_data)
    );

    

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

   

    reg signed [7:0] input_array [0:L-1];

    
    reg signed [7:0] weight_array [0:K-1][0:K-1];

    
    reg signed [AW-1:0] expected_output [0:K-1][0:NP-1];

  
    reg signed [AW-1:0] actual_output [0:K-1][0:NP-1];

    integer i, j;
    integer errors;

    
    initial begin

        
        input_array[0] = 1;
        input_array[1] = 2;
        input_array[2] = 3;
        input_array[3] = 4;
        input_array[4] = 5;
        input_array[5] = 6;
        input_array[6] = 7;
        input_array[7] = 8;

        

        weight_array[0][0] = 1;
        weight_array[0][1] = 2;
        weight_array[0][2] = 3;
        weight_array[0][3] = 4;

        weight_array[1][0] = 5;
        weight_array[1][1] = 6;
        weight_array[1][2] = 7;
        weight_array[1][3] = 8;

        weight_array[2][0] = 9;
        weight_array[2][1] = 10;
        weight_array[2][2] = 11;
        weight_array[2][3] = 12;

        weight_array[3][0] = 13;
        weight_array[3][1] = 14;
        weight_array[3][2] = 15;
        weight_array[3][3] = 16;

        
        expected_output[0][0] = 90;
        expected_output[0][1] = 118;
        expected_output[0][2] = 146;
        expected_output[0][3] = 174;
        expected_output[0][4] = 202;

       
        expected_output[1][0] = 100;
        expected_output[1][1] = 132;
        expected_output[1][2] = 164;
        expected_output[1][3] = 196;
        expected_output[1][4] = 228;

        
        expected_output[2][0] = 110;
        expected_output[2][1] = 146;
        expected_output[2][2] = 182;
        expected_output[2][3] = 218;
        expected_output[2][4] = 254;

       
        expected_output[3][0] = 120;
        expected_output[3][1] = 160;
        expected_output[3][2] = 200;
        expected_output[3][3] = 240;
        expected_output[3][4] = 280;

    end



    task reset_dut;
    begin

        rst_n = 0;

        we = 0;
        ws = 0;

        wrow = 0;
        wcol = 0;
        wd = 0;
        wa = 0;

        start = 0;

        rd_en = 0;
        rd_filter = 0;
        rd_pos = 0;

        repeat(5) @(posedge clk);

        @(negedge clk);
        rst_n = 1;

        repeat(2) @(posedge clk);

    end
    endtask



    task load_inputs;
        integer a;
    begin

        $display("\nLoading input array...");

        ws = 0;
        we = 1;

        for(a = 0; a < L; a = a+1) begin

            @(negedge clk);

            wa = a;
            wd = input_array[a];

            $display("Input[%0d] = %0d", a, input_array[a]);

        end

        @(negedge clk);

        we = 0;
        wd = 0;

        $display("Input loading complete.");

    end
    endtask

    //====================================================
    // TASK 3: LOAD WEIGHTS
    //====================================================

    task load_weights;
        integer r, c;
    begin

        $display("\nLoading weight matrix...");

        we = 1;
        ws = 1;

        for(r = 0; r < K; r = r+1) begin

            for(c = 0; c < K; c = c+1) begin

                @(negedge clk);

                wrow = r;
                wcol = c;
                wd = weight_array[r][c];

                $display("Weight[%0d][%0d] = %0d",
                         r, c, weight_array[r][c]);

            end

        end

        @(negedge clk);

        we = 0;
        ws = 0;
        wd = 0;

        $display("Weight loading complete.");

    end
    endtask



    task start_computation;
    begin

        $display("\nStarting CNN computation...");

        @(negedge clk);
        start = 1;

        @(negedge clk);
        start = 0;

       
        wait(done == 1'b1);

        $display("CNN computation completed.");

        repeat(3) @(posedge clk);

    end
    endtask

 

    task read_outputs;
        integer f, p;
    begin

        $display("\nReading CNN outputs...");

        rd_en = 1;

        for(f = 0; f < K; f = f+1) begin

            for(p = 0; p < NP; p = p+1) begin

                @(negedge clk);

                rd_filter = f;
                rd_pos = p;

                @(posedge clk);
                #1;

                actual_output[f][p] = rd_data;

                $display("Output[%0d][%0d] = %0d",
                         f, p, $signed(rd_data));

            end

        end

        @(negedge clk);
        rd_en = 0;

    end
    endtask


    task compare_outputs;
        integer f, p;
    begin

        errors = 0;

        $display("\n======================================");
        $display("       OUTPUT VERIFICATION");
        $display("======================================");

        for(f = 0; f < K; f = f+1) begin

            for(p = 0; p < NP; p = p+1) begin

                if(actual_output[f][p] === expected_output[f][p]) begin

                    $display("PASS: Filter=%0d Position=%0d Expected=%0d Actual=%0d",
                             f, p,
                             expected_output[f][p],
                             actual_output[f][p]);

                end

                else begin

                    $display("FAIL: Filter=%0d Position=%0d Expected=%0d Actual=%0d",
                             f, p,
                             expected_output[f][p],
                             actual_output[f][p]);

                    errors = errors + 1;

                end

            end

        end

        $display("\n======================================");

        if(errors == 0)
            $display("TEST PASSED: ALL OUTPUTS MATCH");

        else
            $display("TEST FAILED: %0d MISMATCHES", errors);

        $display("======================================");

    end
    endtask

    

    initial begin

        errors = 0;

        reset_dut();

        
        $display("\nINPUT ARRAY:");

        for(i = 0; i < L; i = i+1)
            $write("%0d ", input_array[i]);

        $display("");

       
        $display("\nWEIGHT MATRIX:");

        for(i = 0; i < K; i = i+1) begin

            for(j = 0; j < K; j = j+1)
                $write("%0d ", weight_array[i][j]);

            $display("");

        end

       
        load_inputs();
        load_weights();

       
        start_computation();

        
        read_outputs();

       
        compare_outputs();

        #20;

        $finish;

    end

  

    initial begin

        #100000;

        $display("ERROR: Simulation timeout!");
        $finish;

    end

endmodule
