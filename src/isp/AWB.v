module AWB #(
    parameter   COMS_H      =   1280    ,  // 修改为1280
    parameter   COMS_V      =   720     ,  // 修改为720
    parameter   IMG_HDISP   =   640    ,
    parameter   IMG_VDISP   =   480     
 
)(
    input               clk             ,
    input               rst_n           ,
    input               i_vsync       ,
    input               i_hsync       ,
    input               i_de          ,
    input       [7:0]   i_rdata       ,
    input       [7:0]   i_gdata       ,
    input       [7:0]   i_bdata       ,
    output           o_vsync      ,
    output           o_hsync      ,
    output           o_de         ,
    output reg  [7:0]   o_rdata      ,
    output reg  [7:0]   o_gdata      ,
    output reg  [7:0]   o_bdata   
);

reg   [18:0]     i_vsync_r ;
always @(posedge clk ) begin
    i_vsync_r <={i_vsync_r[17:0],i_vsync};
end

wire   vs_neg;
assign vs_neg = (i_vsync_r[0]==1) && (i_vsync == 0);

reg   [1:0]      vs_neg_r       ;
always @(posedge clk) begin
    vs_neg_r <={vs_neg_r[0],vs_neg};
end
// 修改中心区域计算参数
localparam  HD_DATA_WIDTH   = (IMG_HDISP - COMS_H)>>1   ;
localparam  VD_DATA_WIDTH   = (IMG_VDISP - COMS_V)>>1   ;
reg     [15:0]  h_cnt   ;
reg     [15:0]  v_cnt   ;

always @(posedge clk or negedge rst_n) begin
    if(!rst_n)h_cnt<=0;
    else if(i_de)begin
       if(h_cnt == IMG_HDISP-1) h_cnt<=0;
       else  h_cnt<=h_cnt+1'b1;
    end
    else h_cnt<=0;
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n)v_cnt<=0;
    else if(h_cnt == IMG_HDISP-1)begin
       if(v_cnt == IMG_VDISP-1) v_cnt<=0;
       else  v_cnt<=v_cnt+1'b1;
    end
end

wire    sum_flag    ;
assign  sum_flag = (v_cnt >= VD_DATA_WIDTH    && v_cnt < VD_DATA_WIDTH  +  COMS_V   
                && h_cnt >= HD_DATA_WIDTH -1 && h_cnt < HD_DATA_WIDTH  +  COMS_H );

reg [31:0]   rsum,gsum,bsum;  // 扩大位宽
always @(posedge clk or negedge rst_n) begin
    if(rst_n==0||vs_neg_r[1]) begin
        rsum<='b0;
        gsum<='b0;
        bsum<='b0;
    end 
    else if(i_de&&sum_flag) begin
        rsum<=rsum+i_rdata;
        gsum<=gsum+i_gdata;
        bsum<=bsum+i_bdata;        
    end
end

// 计算平均值 - 使用正常除法
reg  [31:0]   pixel_count;
reg  [7:0]    rv, gv, bv;
reg  [31:0]   rv_temp, gv_temp, bv_temp;

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        pixel_count <= 0;
    end 
    else if(vs_neg) begin
        pixel_count <= COMS_H * COMS_V;  // 1280 * 720
    end
end

// 计算通道平均值
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        rv_temp <= 0;
        gv_temp <= 0;
        bv_temp <= 0;
        rv <= 0;
        gv <= 0;
        bv <= 0;
    end 
    else if(vs_neg_r[0]) begin
        // 正常除法运算
        rv_temp <= rsum / pixel_count;
        gv_temp <= gsum / pixel_count;
        bv_temp <= bsum / pixel_count;
        
        // 限制在0-255范围内
        rv <= (rv_temp > 255) ? 8'd255 : rv_temp[7:0];
        gv <= (gv_temp > 255) ? 8'd255 : gv_temp[7:0];
        bv <= (bv_temp > 255) ? 8'd255 : bv_temp[7:0];
    end
end

// 计算Kv
reg  [9:0]  kv_temp;  // 扩大位宽
reg  [7:0]  kv;
always @(posedge clk or negedge rst_n) begin
   if(!rst_n) begin
       kv_temp <= 0;
       kv <= 0;
   end 
   else begin
       kv_temp <= (rv + gv + bv);
       kv <= kv_temp / 3; 
   end
end

// 白平衡调整计算
reg     [18:0]      i_de_r;
reg     [18:0]      i_hsync_r;
reg     [18:0]      i_vsync_r_delay;

always @(posedge clk) begin
    i_de_r          <= {i_de_r[17:0], i_de};
    i_hsync_r       <= {i_hsync_r[17:0], i_hsync};
    i_vsync_r_delay <= {i_vsync_r_delay[17:0], i_vsync};
end

// 白平衡计算流水线
reg  [15:0]  mult_r, mult_g, mult_b;
reg  [7:0]   divisor_r, divisor_g, divisor_b;
reg          calc_valid;

// 乘法阶段
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        mult_r <= 0;
        mult_g <= 0;
        mult_b <= 0;
        divisor_r <= 0;
        divisor_g <= 0;
        divisor_b <= 0;
        calc_valid <= 0;
    end 
    else if(i_de) begin
        mult_r <= i_rdata * kv;
        mult_g <= i_gdata * kv;
        mult_b <= i_bdata * kv;
        divisor_r <= rv;
        divisor_g <= gv;
        divisor_b <= bv;
        calc_valid <= 1;
    end 
    else begin
        calc_valid <= 0;
    end
end

// 除法阶段 - 使用正常除法
reg  [15:0]  div_r, div_g, div_b;
reg          div_valid;

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        div_r <= 0;
        div_g <= 0;
        div_b <= 0;
        div_valid <= 0;
    end 
    else if(calc_valid) begin
        // 防止除零，使用条件判断
        div_r <= (divisor_r == 0) ? mult_r[7:0] : mult_r / divisor_r;
        div_g <= (divisor_g == 0) ? mult_g[7:0] : mult_g / divisor_g;
        div_b <= (divisor_b == 0) ? mult_b[7:0] : mult_b / divisor_b;
        div_valid <= 1;
    end 
    else begin
        div_valid <= 0;
    end
end

// 输出阶段 - 限制在0-255范围内
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        o_rdata <= 0;
        o_gdata <= 0;
        o_bdata <= 0;
    end 
    else if(div_valid) begin
        o_rdata <= (div_r > 255) ? 8'hff : div_r[7:0];
        o_gdata <= (div_g > 255) ? 8'hff : div_g[7:0];
        o_bdata <= (div_b > 255) ? 8'hff : div_b[7:0];
    end 
    else begin
        // 非有效数据时输出原始数据或默认值
        o_rdata <= i_rdata;
        o_gdata <= i_gdata;
        o_bdata <= i_bdata;
    end
end

// 同步信号延迟
    assign o_de     = i_de_r[5];      
    assign o_vsync  = i_vsync_r_delay[5];
    assign o_hsync  = i_hsync_r[5];

endmodule