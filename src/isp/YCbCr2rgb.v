`timescale 1ns / 1ps
module YCbCr2rgb(
    input         clk     ,
    input         rst_n   ,
    input [7:0]   i_y   ,
    input [7:0]   i_cb   ,
    input [7:0]   i_cr   ,
    input         i_valid ,
    input         i_hsync ,
    input         i_vsync ,
    output [7:0]  o_eq_r     ,   //灰度值
    output [7:0]  o_eq_g    ,
    output [7:0]  o_eq_b    ,
    output        o_valid ,
    output        o_hsync ,
    output        o_vsync 
    );
    
    reg [15:0] temp0_y ;
    reg [15:0] temp0_cb;
    reg [15:0] temp0_cr;

    reg [15:0] temp1_y ;
    reg [15:0] temp1_cb;
    reg [15:0] temp1_cr;

    reg [15:0] temp2_y ;
    reg [15:0] temp2_cb;
    reg [15:0] temp2_cr;
    
    reg [15:0] temp0_r;
    reg [15:0] temp0_g;
    reg [15:0] temp0_b;
    
    reg [1:0] valid_reg;   
    reg [1:0] hsync_reg;  
    reg [1:0] vsync_reg;  
    
    always @(posedge clk or negedge rst_n)begin
        if(!rst_n)begin
            temp0_y  <= 0;
            temp0_cb <= 0;
            temp0_cr <= 0;
            temp1_y  <= 0;
            temp1_cb <= 0;
            temp1_cr <= 0;
            temp2_y  <= 0;
            temp2_cb <= 0;
            temp2_cr <= 0;
        end
        else begin
            temp0_y <= i_y * 298;
            // temp0_cb <= i_cb * 0;
            temp0_cr <= i_cr * 409;
            temp1_y  <= i_y * 298;
            temp1_cb <= i_cb * 100;
            temp1_cr <= i_cr * 208;
            temp2_y  <= i_y * 298;
            temp2_cb <= i_cb * 516;
            // temp2_cr <= i_cr * 0;
        end
    end
    
    always @(posedge clk or negedge rst_n)begin
        if(!rst_n) begin
            temp0_r <= 0;
            temp0_g <= 0;
            temp0_b <= 0;
        end
        else begin
            temp0_r <= temp0_y + temp0_cr - 57088;
            temp0_g <= temp1_y - temp1_cb - temp1_cr + 34816;
            temp0_b <= temp2_y + temp2_cb - 70912;
        end
    end
    
    always @(posedge clk)begin
        valid_reg <= {valid_reg[0],i_valid};
        hsync_reg <= {hsync_reg[0],i_hsync};
        vsync_reg <= {vsync_reg[0],i_vsync};
    end 
    
    // 添加范围限制，确保RGB值在0-255之间
    assign o_eq_r = (temp0_r < 0) ? 8'd0 : (temp0_r[15:8] > 255) ? 8'd255 : temp0_r[15:8];
    assign o_eq_g = (temp0_g < 0) ? 8'd0 : (temp0_g[15:8] > 255) ? 8'd255 : temp0_g[15:8];
    assign o_eq_b = (temp0_b < 0) ? 8'd0 : (temp0_b[15:8] > 255) ? 8'd255 : temp0_b[15:8];

    assign o_valid = valid_reg[1];
    assign o_hsync = hsync_reg[1];
    assign o_vsync = vsync_reg[1];
    
    
endmodule