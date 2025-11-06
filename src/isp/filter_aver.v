`timescale 1ns / 1ps
module aver_filter(
input            clk     ,
input            rst_n   ,
input  [7:0]     i_pixel ,
input            i_vsync ,
input            i_hsync ,
input            i_valid ,
//----------------------------
output [7:0]    o_pixel  ,
output  reg     o_hsync  ,
output  reg     o_vsync  ,
output  reg     o_valid   
    );
    
    wire [7:0]   a0,a1,a2 ;
    wire [7:0]   b0,b1,b2 ;
    wire [7:0]   c0,c1,c2 ;
    
    reg [11:0]  sum;
    
    wire    template3x3_hsync;
    wire    template3x3_vsync;
    wire    template3x3_valid;
    
    
    always @(posedge clk) begin
        sum <=a0+a1+a2+b0+b2+c0+c1+c2;
    end
    
    assign o_pixel = sum[10:3];
    
    always @(posedge clk) begin
            o_hsync <= template3x3_hsync;
            o_vsync <= template3x3_vsync;
            o_valid <= template3x3_valid;
    end
    
    
    
    template3x3 template3x3_u(
	.  clk     (clk),
	.  rst_n   (rst_n),
	.  i_pixel (i_pixel),
	.  i_vsync (i_vsync),
	.  i_hsync (i_hsync),
	.  i_valid (i_valid),
	. a0(a0),.a1(a1),.a2 (a2),
	. b0(b0),.b1(b1),.b2 (b2),
	. c0(c0),.c1(c1),.c2 (c2),
	. o_hsync  (template3x3_hsync),
	. o_vsync  (template3x3_vsync),
	. o_valid  (template3x3_valid) 
    );
    
    
    
    
endmodule