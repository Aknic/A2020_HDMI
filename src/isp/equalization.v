`timescale 1ns / 1ps
module equalization(
    input         clk     ,
    input         rst_n   ,
    input [7:0]   i_y     ,
    input         i_valid ,
    input         i_hsync ,
    input         i_vsync ,
    output [7:0]  o_y     ,
    output reg    o_valid ,
    output reg    o_hsync ,
    output reg    o_vsync ,
    //--灰度直方图统计结果-----------------------
    input [19:0]  i_histogram,
    input         i_histogram_valid
);
    
    reg [19:0] data [255:0] ;
    reg [7:0]  addr;
    reg [19:0] equalization;
    integer i;
    
    always @(posedge clk) begin
        if(!rst_n)
            addr <= 0;
        else if(i_histogram_valid)
            addr <= addr+1;
    end
    
 
    always @ (posedge clk) begin
        if(!rst_n )begin   //下降沿 对存储器清零
            for(i=0; i < 256; i=i+1) begin
                data[i] <= 0; 
            end
        end
        else if(i_histogram_valid) begin
            if(addr == 0)
                data[0] <= i_histogram;
            else 
                data[addr] <= i_histogram+data[addr-1];   //当前输入值 + 加上上一次的总和
        end
    end
    
    // 添加图像尺寸参数（1280x720）
    localparam IMAGE_WIDTH = 1280;
    localparam IMAGE_HEIGHT = 720;
    // 预计算总像素数和缩放因子
    localparam TOTAL_PIXELS = IMAGE_WIDTH * IMAGE_HEIGHT; // 921600
    
    // 使用移位操作代替除法：255/TOTAL_PIXELS ≈ 255/(921600) ≈ 274/1000000
    // 使用定点数表示缩放因子（16位小数部分）
    localparam SCALE_FACTOR = 17'd274; // 约等于255/921600 * 65536
    
    // 计算均衡化映射值（使用定点乘法和移位）
    reg [31:0] temp_mult; // 乘法结果
    reg [15:0] temp_eq;   // 最终均衡化结果
    
    always @(posedge clk)begin
        if(!rst_n) begin
            temp_mult <= 0;
            temp_eq <= 0;
        end 
        else begin
            // 第一步：data[i_y] * SCALE_FACTOR（定点乘法）
            temp_mult <= data[i_y] * SCALE_FACTOR;
            
            // 第二步：右移16位完成除法，并加上四舍五入
            temp_eq <= (temp_mult[31:16] + (temp_mult[15] ? 16'd1 : 16'd0));
        end
    end
    
    always @(posedge clk) begin
        o_valid <= i_valid;
        o_hsync <= i_hsync;
        o_vsync <= i_vsync;
    end
    
    // 确保输出在0-255范围内（简化版范围限制）
    assign o_y = (temp_eq > 255) ? 8'd255 : temp_eq[7:0];
    
endmodule
