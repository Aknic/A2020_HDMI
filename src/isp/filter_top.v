`timescale 1ns / 1ps
module filter_top(
        input            clk     ,
        input            rst_n   ,
        input  [23:0]    i_rgb,
        input            i_vsync ,
        input            i_hsync ,
        input            i_valid ,
        //----------------------------
        output [23:0]   o_rgb ,
        output          o_hsync  ,
        output          o_vsync  ,
        output          o_valid   
    );
    
    
    aver_filter aver_filter_u1(
        . clk    (clk),
        . rst_n  (rst_n),
        . i_pixel(i_rgb[23:16]),
        . i_vsync(i_vsync),
        . i_hsync(i_hsync),
        . i_valid(i_valid),
        .o_pixel (o_rgb[23:16]),
        .o_hsync (o_hsync),
        .o_vsync (o_vsync),
        .o_valid (o_valid) 
    );
    
    aver_filter aver_filter_u2(
        .clk    (clk),
        .rst_n  (rst_n),
        .i_pixel(i_rgb[15:8]),
        .i_vsync(i_vsync),
        .i_hsync(i_hsync),
        .i_valid(i_valid),
        .o_pixel (o_rgb[15:8]),
        .o_hsync (),
        .o_vsync (),
        .o_valid () 
    );
    
    aver_filter aver_filter_u3(
        .clk    (clk),
        .rst_n  (rst_n),
        .i_pixel(i_rgb[7:0]),
        .i_vsync(i_vsync),
        .i_hsync(i_hsync),
        .i_valid(i_valid),
        .o_pixel (o_rgb[7:0]),
        .o_hsync (),
        .o_vsync (),
        .o_valid () 
    );
 
    
endmodule