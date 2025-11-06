`timescale 1ns / 1ps
module histogram_adjust(
    input         clk     ,
    input         rst_n   ,
    input [7:0]   i_y     ,
    input         i_valid ,
    input         i_hsync ,
    input         i_vsync ,
    //----输出统计结果------------------------------
    output [19:0] o_histogram,
    output reg    o_histogram_valid
);
    
    // 256个灰度级的直方图统计数组，使用20位确保不会溢出（1280x720=921600）
    reg [19:0] histogram [255:0] ;
    
    // 用于检测vsync边沿的寄存器
    reg [1:0]  vsync_edge_det    ;
    
    // 读取直方图数据的地址计数器
    reg [7:0]  read_addr;
    
    // 用于初始化数组的整数变量
    integer i;
    
    // 直方图统计逻辑
    always @(posedge clk)begin
        if(!rst_n || (~vsync_edge_det[0] && vsync_edge_det[1]))begin   //复位或vsync下降沿时清零
            for(i=0; i < 256; i=i+1)begin
                histogram[i] <= 0; 
            end
        end
        else if(i_valid)begin
            // 当像素有效时，对应灰度级的计数器加1
            histogram[i_y] <= histogram[i_y] + 1;
        end
    end
    
    // vsync边沿检测
    always @(posedge clk)begin
        vsync_edge_det <= {vsync_edge_det[0], i_vsync};
    end
    
    // 直方图输出控制信号生成
    always @(posedge clk)begin
        if(!rst_n || read_addr == 255)
            o_histogram_valid <= 1'b0;  // 复位或读取完成时无效
        else if(vsync_edge_det[0] && ~vsync_edge_det[1])   // vsync上升沿开始输出
            o_histogram_valid <= 1'b1;
    end
    
    // 读取地址计数器
    always @(posedge clk)begin
        if(!rst_n)
            read_addr <= 8'd0;
        else if(o_histogram_valid)begin
            // 有效时递增地址，到达255时停止递增（由valid信号控制）
            read_addr <= read_addr + 1;
        end
    end
    
    // 输出当前地址的直方图数据
    assign o_histogram = histogram[read_addr];
    
endmodule