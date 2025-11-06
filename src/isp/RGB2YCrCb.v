`timescale 1ns / 1ps
module RGB2YCbCr(
    input         clk     ,
    input         rst_n   ,
    input [7:0]   i_rgb_r   ,
    input [7:0]   i_rgb_g   ,
    input [7:0]   i_rgb_b   ,
    input         i_valid ,
    input         i_hsync ,
    input         i_vsync ,
    output [7:0]  o_y     ,   //灰度值
    output [7:0]  o_cb    ,
    output [7:0]  o_cr    ,
    output        o_valid ,
    output        o_hsync ,
    output        o_vsync 
    );
    
    reg [15:0] temp0_r;
    reg [15:0] temp0_g;
    reg [15:0] temp0_b;

    reg [15:0] temp1_r;
    reg [15:0] temp1_g;
    reg [15:0] temp1_b;

    reg [15:0] temp2_r;
    reg [15:0] temp2_g;
    reg [15:0] temp2_b;
    
    reg [15:0] temp0_y;
    reg [15:0] temp0_cb;
    reg [15:0] temp0_cr;
    
    reg [1:0] valid_reg;   
    reg [1:0] hsync_reg;  
    reg [1:0] vsync_reg;  
    
    always @(posedge clk)begin
        if(!rst_n)begin
            temp0_r <= 0;
            temp0_g <= 0;
            temp0_b <= 0;
            temp1_r <= 0;
            temp1_g <= 0;
            temp1_b <= 0;
            temp2_r <= 0;
            temp2_g <= 0;
            temp2_b <= 0;
        end
        else begin
            temp0_r <= i_rgb_r * 76;
            temp1_r <= i_rgb_r * 43;
            temp2_r <= i_rgb_r * 128;
            temp0_g <= i_rgb_g * 150;
            temp1_g <= i_rgb_g * 84;
            temp2_g <= i_rgb_g * 107;
            temp0_b <= i_rgb_b * 29;           
            temp1_b <= i_rgb_b * 128;        
            temp2_b <= i_rgb_b * 20;
        end
    end
    
    always @(posedge clk)begin
        if(!rst_n) begin
            temp0_y <= 0;
            temp0_cb <= 0;
            temp0_cr <= 0;
        end
        else begin
            temp0_y <= temp0_r + temp0_g + temp0_b;
            temp0_cb <= temp1_b - temp1_r - temp1_g + 32768;
            temp0_cr <= temp2_r - temp2_g - temp2_b + 32768;
        end
    end
    
    always @(posedge clk)begin
        valid_reg <= {valid_reg[0],i_valid};
        hsync_reg <= {hsync_reg[0],i_hsync};
        vsync_reg <= {vsync_reg[0],i_vsync};
    end 
    
    assign o_y  = temp0_y[15:8];
    assign o_cb = temp0_cb[15:8];
    assign o_cr = temp0_cr[15:8];

    assign o_valid = valid_reg[1];
    assign o_hsync = hsync_reg[1];
    assign o_vsync = vsync_reg[1];
    
    
endmodule