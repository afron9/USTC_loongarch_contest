`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/02 10:45:12
// Design Name: 
// Module Name: mul_div_top
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module mul_div_top(
    input clk,
    input rst,
    input [31:0] src1,//乘法，被除数
    input [31:0] src2,//除数
    input [13:0] op, //
//    input [31:0] imm,//csr地址
    //input [4:0] func,
    output [31:0] result,

    //与csr_reg交互
    // input [31:0] csr_rd_data,
    // output [31:0] csr_wr_data,
    // output [13:0] csr_rd_addr,
    // output [13:0] csr_wr_addr,
    // output csr_wr_en,
    // input [31:0]era_out,

    // input [63:0] timer_64_out,
    // input is_privileged,
    // output excp,
    // output ertn,

    output ready,
    output div_ready
    // output busy
    );

  div  div_inst (
    .clock(clk),
    .reset(rst),
    .src1(src1),
    .src2(src2),
    .op(op_div),
    .res(res_div),
    .busy(busy),
    .ready(ready1)
  );

  mul  mul_inst (
    .clk(clk),
    .rstn(~rst),
    .src1(src1),
    .src2(src2),
    .sign(sign),
    .h_l(h_l),
    .ready(ready2),
    .use_mul(use_mul),
    .res(res_mul)
  );

    wire [2:0] op_div;
    wire sign;
    wire h_l;
    wire [31:0] res_div;
    wire [31:0] res_mul;
    //wire csr_wr_en;

    wire ready1;
    wire ready2;
    reg ready0;
    wire ready0_T;
    reg ready0_T_1;

    //assign ertn = use_ertn & is_privileged; //

    assign ready0_T = use_csr|use_tlb|use_ertn|use_idle|use_time;

    always @(posedge clk ) begin
      ready0_T_1 <= ready0_T;
      ready0 <= ready0_T_1;
    end
    wire use_div;
    assign use_div = op[3] | op[4] | op[5] | op[6];
    wire use_mul;
    assign use_mul = op[0] | op[1] | op[2];
    wire use_csr;
    assign use_csr = op[7] | op[8] | op[9];
    wire use_tlb;
    assign use_tlb = op[13];
    wire use_ertn;
    assign use_ertn = op[10];
    wire use_idle;
    assign use_idle = op[11];
    wire use_time;
    assign use_time = op[12];

    // wire [31:0] result_csr;
    // wire [31:0]mask;

    //assign csr_wr_en = is_privileged?(op[8] | op[9]):1'b0;
    //assign csr_wr_addr = imm[13:0];
    // assign csr_rd_addr = use_csr? imm[13:0] : 14'h40; //前者读csr寄存器，后者是tid指令读tid
    // assign csr_rd_addr = 14'h40;
    // assign result_csr = csr_rd_data;
    // assign mask = src1;
    // assign csr_wr_data = op[8] ? src2: ((src2 & mask) | (result_csr & ~mask));

    assign sign = op[0]|op[1];
    assign h_l = op[1]|op[2];

    assign op_div = {3{op[3]}}&{3'b100}|
                    {3{op[4]}}&{3'b101}|
                    {3{op[5]}}&{3'b110}|
                    {3{op[6]}}&{3'b111}; 
    
    //assign excp = (use_csr | use_tlb | use_ertn | use_idle)&(~is_privileged);

    assign ready_T = ready0 | ready1 | ready2;
    // reg [4:0] func_T;
    // reg use_time_T;
    // reg [31:0]result_csr_T;
    // reg [63:0] timer_64_out_T;
    // reg [4:0] func_T2;
    // reg use_time_T2;
    // reg [31:0]result_csr_T2;
    // reg [63:0] timer_64_out_T2;

    // always @(posedge clk ) begin
    //   // func_T <= func;
    //   use_time_T <= use_time;
    //   result_csr_T <= result_csr;
    //   timer_64_out_T <= timer_64_out;
    //   // func_T2 <= func_T;
    //   use_time_T2 <= use_time_T;
    //   result_csr_T2 <= result_csr_T;
    //   timer_64_out_T2 <= timer_64_out_T;
    // end
    
    wire [31:0]result_T;//tlb还没写
    assign result_T = {32{ready1}}& res_div |
                    {32{ready2}}&res_mul ;
                    // {32{use_csr|(func[0]&use_time&(~func[1]))}}&result_csr |
                    // {32{(func_T2[0]&use_time_T2&(~func_T2[1]))}}&result_csr_T2 |  //tid指令
                    // {32{use_tlb}}& 32'h00000000 |
                    // {32{use_ertn}}&era_out | //ertn返回era
                    // {32{use_ertn}}&32'h00000000 | //假设ertn返回值为0
                    // {32{use_idle}}&32'h00000000 | //假设空闲状态返回值为0
                    // {32{use_time_T2&func_T2[1]&(~func_T2[0])}}&timer_64_out_T2[31:0] |
                    // {32{use_time_T2&func_T2[1]&func_T2[0]}}&timer_64_out_T2[63:32]; //假设时间相关操作返回当前时间

    // always @(posedge clk) begin
    //     if (rst) begin
    //         result <= 32'h00000000;
    //         ready <= 1'b0;
    //     end else begin
    //         result <= result_T;
    //         ready <= ready_T;
    //     end
    // end

assign ready = ready_T;
assign result = result_T;
assign div_ready = ready1;
endmodule
