`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/06/05 15:38:01
// Design Name: 
// Module Name: mul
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


module mul(
    input clk,
    input rstn,

    input [31:0] src1,     //被乘数
    input [31:0] src2,     //乘数
    input sign,//使能选择1有符号，0无符号
    input h_l,//使能选择1高位，0低位
    output [31:0] res,    //积高32位

    input use_mul, //使能选择1使用乘法器，0使用除法器
    input flush,
    output ready //ready信号
    );
 
wire [31:0]sign_;
assign sign_ = sign ? {32{src1[31]}} : 32'b0;

wire [63:0]booth_1_src1;
wire [2:0]booth_1_src2;
wire [63:0]booth_1_out;
wire booth_1_add1;
assign booth_1_src1 = {sign_[30:0], src1, 1'b0};
assign booth_1_src2 = src2[2:0];
booth  booth_inst1 (
    .a(booth_1_src1),
    .b(booth_1_src2),
    .out(booth_1_out),
    .add1(booth_1_add1)
  );

wire [63:0]booth_2_src1;
wire [2:0]booth_2_src2;
wire [63:0]booth_2_out;
wire booth_2_add1;
assign booth_2_src1 = {sign_[28:0], src1, 3'b0};
assign booth_2_src2 = src2[4:2];
booth  booth_inst2 (
    .a(booth_2_src1),
    .b(booth_2_src2),
    .out(booth_2_out),
    .add1(booth_2_add1)
  );    


wire [63:0]booth_3_src1;
wire [2:0]booth_3_src2;
wire [63:0]booth_3_out;
wire booth_3_add1;
assign booth_3_src1 = {sign_[26:0], src1, 5'b0};
assign booth_3_src2 = src2[6:4];
booth  booth_inst3 (
    .a(booth_3_src1),
    .b(booth_3_src2),
    .out(booth_3_out),
    .add1(booth_3_add1)
  );

wire [63:0]booth_4_src1;
wire [2:0]booth_4_src2;
wire [63:0]booth_4_out;
wire booth_4_add1;
assign booth_4_src1 = {sign_[24:0], src1, 7'b0};
assign booth_4_src2 = src2[8:6];
booth  booth_inst4 (
    .a(booth_4_src1),
    .b(booth_4_src2),
    .out(booth_4_out),
    .add1(booth_4_add1)
  );    

wire [63:0]booth_5_src1;
wire [2:0]booth_5_src2;
wire [63:0]booth_5_out;
wire booth_5_add1;
assign booth_5_src1 = {sign_[22:0], src1, 9'b0};
assign booth_5_src2 = src2[10:8];
booth  booth_inst5 (
    .a(booth_5_src1), 
    .b(booth_5_src2),
    .out(booth_5_out),
    .add1(booth_5_add1)
  );

wire [63:0]booth_6_src1;
wire [2:0]booth_6_src2;
wire [63:0]booth_6_out;
wire booth_6_add1;
assign booth_6_src1 = {sign_[20:0], src1, 11'b0};
assign booth_6_src2 = src2[12:10];
booth  booth_inst6 (
    .a(booth_6_src1),
    .b(booth_6_src2),
    .out(booth_6_out),
    .add1(booth_6_add1)
  );

wire [63:0]booth_7_src1;
wire [2:0]booth_7_src2;
wire [63:0]booth_7_out;
wire booth_7_add1;
assign booth_7_src1 = {sign_[18:0], src1, 13'b0};
assign booth_7_src2 = src2[14:12];
booth  booth_inst7 (
    .a(booth_7_src1),
    .b(booth_7_src2),
    .out(booth_7_out), 
    .add1(booth_7_add1)
  );

wire [63:0]booth_8_src1;
wire [2:0]booth_8_src2;
wire [63:0]booth_8_out;
wire booth_8_add1;
assign booth_8_src1 = {sign_[16:0], src1, 15'b0};
assign booth_8_src2 = src2[16:14];
booth  booth_inst8 (
    .a(booth_8_src1),
    .b(booth_8_src2),
    .out(booth_8_out),
    .add1(booth_8_add1)
  );

wire [63:0]booth_9_src1;
wire [2:0]booth_9_src2;
wire [63:0]booth_9_out;
wire booth_9_add1; 
assign booth_9_src1 = {sign_[14:0], src1, 17'b0};
assign booth_9_src2 = src2[18:16];
booth  booth_inst9 (
    .a(booth_9_src1),
    .b(booth_9_src2),
    .out(booth_9_out),
    .add1(booth_9_add1)
  );

wire [63:0]booth_10_src1;
wire [2:0]booth_10_src2;
wire [63:0]booth_10_out;
wire booth_10_add1;
assign booth_10_src1 = {sign_[12:0], src1, 19'b0};
assign booth_10_src2 = src2[20:18];
booth  booth_inst10 (
    .a(booth_10_src1),
    .b(booth_10_src2),
    .out(booth_10_out),
    .add1(booth_10_add1)
  );

wire [63:0]booth_11_src1;
wire [2:0]booth_11_src2;
wire [63:0]booth_11_out;
wire booth_11_add1;
assign booth_11_src1 = {sign_[10:0], src1, 21'b0};
assign booth_11_src2 = src2[22:20];
booth  booth_inst11 (
    .a(booth_11_src1),
    .b(booth_11_src2),
    .out(booth_11_out),
    .add1(booth_11_add1)
  );   

wire [63:0]booth_12_src1;
wire [2:0]booth_12_src2;
wire [63:0]booth_12_out;
wire booth_12_add1;
assign booth_12_src1 = {sign_[8:0], src1, 23'b0};
assign booth_12_src2 = src2[24:22];
booth  booth_inst12 (
    .a(booth_12_src1),
    .b(booth_12_src2),
    .out(booth_12_out),
    .add1(booth_12_add1)
  );

wire [63:0]booth_13_src1;
wire [2:0]booth_13_src2;
wire [63:0]booth_13_out;
wire booth_13_add1;
assign booth_13_src1 = {sign_[6:0], src1, 25'b0};
assign booth_13_src2 = src2[26:24];
booth  booth_inst13 (
    .a(booth_13_src1),
    .b(booth_13_src2),
    .out(booth_13_out),
    .add1(booth_13_add1)
  );

wire [63:0]booth_14_src1;
wire [2:0]booth_14_src2;
wire [63:0]booth_14_out;
wire booth_14_add1;
assign booth_14_src1 = {sign_[4:0], src1, 27'b0};
assign booth_14_src2 = src2[28:26];
booth  booth_inst14 (
    .a(booth_14_src1),
    .b(booth_14_src2),
    .out(booth_14_out),
    .add1(booth_14_add1)
  );

wire [63:0]booth_15_src1;
wire [2:0]booth_15_src2;
wire [63:0]booth_15_out;
wire booth_15_add1;
assign booth_15_src1 = {sign_[2:0], src1, 29'b0};
assign booth_15_src2 = src2[30:28];
booth  booth_inst15 (
    .a(booth_15_src1),
    .b(booth_15_src2),
    .out(booth_15_out),
    .add1(booth_15_add1)
  );

wire [63:0]booth_16_src1;
wire [2:0]booth_16_src2;
wire [63:0]booth_16_out;
wire booth_16_add1;
assign booth_16_src1 = {sign_[0], src1, 31'b0};
assign booth_16_src2 = {sign&src2[31], src2[31:30]};
booth  booth_inst16 (
    .a(booth_16_src1),
    .b(booth_16_src2),
    .out(booth_16_out),
    .add1(booth_16_add1)
  );

wire [63:0]booth_0_src1;
// wire [2:0]booth_0_src2;
// wire [63:0]booth_0_out;
// wire booth_0_add1;
assign booth_0_src1 = {sign_[31:0], src1};
// assign booth_0_src2 = {src2[0], 2'b10};
// booth  booth_inst0 (
//     .a(booth_0_src1),
//     .b(booth_0_src2),
//     .out(booth_0_out),
//     .add1(booth_0_add1)
//   );
  wire [63:0]booth_0_out;
  wire booth_0_add1;
  assign booth_0_out = src2[0] ? (~booth_0_src1) : 64'b0; //如果src2[0]为1，则乘以src1，否则为0
  assign booth_0_add1 = src2[0]; 

reg [63:0]num_0;
reg [63:0]num_1;
reg [63:0]num_2;
reg [63:0]num_3;
reg [63:0]num_4;
reg [63:0]num_5;
reg [63:0]num_6;
reg [63:0]num_7;
reg [63:0]num_8;
reg [63:0]num_9;
reg [63:0]num_10;
reg [63:0]num_11;
reg [63:0]num_12;
reg [63:0]num_13;
reg [63:0]num_14;
reg [63:0]num_15;
reg [63:0]num_16;
reg [16:0]add1;
reg h_l_temp;

reg ready1;
reg ready2;

always @(posedge clk ) begin
    if (!rstn) begin
        num_0 <= 64'b0;
        num_1 <= 64'b0;
        num_2 <= 64'b0;
        num_3 <= 64'b0;
        num_4 <= 64'b0;
        num_5 <= 64'b0;
        num_6 <= 64'b0;
        num_7 <= 64'b0;
        num_8 <= 64'b0;
        num_9 <= 64'b0;
        num_10 <= 64'b0;
        num_11 <= 64'b0;
        num_12 <= 64'b0;
        num_13 <= 64'b0;
        num_14 <= 64'b0;
        num_15 <= 64'b0;
        num_16 <= 64'b0;
        add1 <= 17'b0;
        h_l_temp <= 1'b0;
        ready1 <= 1'b0;
    end else begin
        num_0 <= booth_0_out;
        num_1 <= booth_1_out;
        num_2 <= booth_2_out;
        num_3 <= booth_3_out;
        num_4 <= booth_4_out;
        num_5 <= booth_5_out;
        num_6 <= booth_6_out;
        num_7 <= booth_7_out;
        num_8 <= booth_8_out;
        num_9 <= booth_9_out;
        num_10 <= booth_10_out;
        num_11 <= booth_11_out;
        num_12 <= booth_12_out;
        num_13 <= booth_13_out;
        num_14 <= booth_14_out;
        num_15 <= booth_15_out;
        num_16 <= booth_16_out;
        add1 <= {booth_16_add1, booth_15_add1, booth_14_add1, booth_13_add1, 
                 booth_12_add1, booth_11_add1, booth_10_add1, booth_9_add1,
                 booth_8_add1, booth_7_add1, booth_6_add1, booth_5_add1,
                 booth_4_add1, booth_3_add1, booth_2_add1, booth_1_add1,
                 booth_0_add1};
        h_l_temp <= h_l;

        if (use_mul) begin
            ready1 <= (1'b1)&(~flush);
        end else begin
            ready1 <= 1'b0;
        end

    end
end

wire [16:0]wallce_src1;
wire [14:0]wallce_cin1;
wire wallce_sum1;
wire [14:0]wallce_cout1;
wire wallce_c1;
assign wallce_src1 = {num_16[0], num_15[0], num_14[0], num_13[0], num_12[0], 
                       num_11[0], num_10[0], num_9[0], num_8[0], num_7[0],
                       num_6[0], num_5[0], num_4[0], num_3[0], num_2[0],
                       num_1[0], num_0[0]};
assign wallce_cin1 = {add1[14], add1[13], add1[12],
                      add1[11], add1[10], add1[9], add1[8], add1[7],
                      add1[6], add1[5], add1[4], add1[3], add1[2],
                      add1[1], add1[0]};
WallceTree_1bit wallce_inst1 (
    .src(wallce_src1),
    .cin(wallce_cin1),
    .sum(wallce_sum1),
    .cout(wallce_cout1),
    .c(wallce_c1)
  );

wire [16:0]wallce_src2;
wire [14:0]wallce_cin2;
wire wallce_sum2;
wire [14:0]wallce_cout2;
wire wallce_c2;
assign wallce_src2 = {num_16[1], num_15[1], num_14[1], num_13[1], num_12[1],
                       num_11[1], num_10[1], num_9[1], num_8[1], num_7[1],
                       num_6[1], num_5[1], num_4[1], num_3[1], num_2[1],
                       num_1[1], num_0[1]};
assign wallce_cin2 = wallce_cout1;
WallceTree_1bit wallce_inst2 (
    .src(wallce_src2),
    .cin(wallce_cin2),
    .sum(wallce_sum2),
    .cout(wallce_cout2),
    .c(wallce_c2)
  );

wire [16:0]wallce_src3;
wire [14:0]wallce_cin3;
wire wallce_sum3;
wire [14:0]wallce_cout3;
wire wallce_c3;
assign wallce_src3 = {num_16[2], num_15[2], num_14[2], num_13[2], num_12[2],
                       num_11[2], num_10[2], num_9[2], num_8[2], num_7[2],
                       num_6[2], num_5[2], num_4[2], num_3[2], num_2[2],
                       num_1[2], num_0[2]};
assign wallce_cin3 = wallce_cout2;
WallceTree_1bit wallce_inst3 (
    .src(wallce_src3),
    .cin(wallce_cin3),
    .sum(wallce_sum3),
    .cout(wallce_cout3),
    .c(wallce_c3)
  );

wire [16:0]wallce_src4;
wire [14:0]wallce_cin4;
wire wallce_sum4;
wire [14:0]wallce_cout4;
wire wallce_c4;
assign wallce_src4 = {num_16[3], num_15[3], num_14[3], num_13[3], num_12[3],
                       num_11[3], num_10[3], num_9[3], num_8[3], num_7[3],
                       num_6[3], num_5[3], num_4[3], num_3[3], num_2[3],
                       num_1[3], num_0[3]};
assign wallce_cin4 = wallce_cout3;
WallceTree_1bit wallce_inst4 (
    .src(wallce_src4),
    .cin(wallce_cin4),
    .sum(wallce_sum4),
    .cout(wallce_cout4),
    .c(wallce_c4)
  );

wire [16:0]wallce_src5;
wire [14:0]wallce_cin5;
wire wallce_sum5;
wire [14:0]wallce_cout5;
wire wallce_c5;
assign wallce_src5 = {num_16[4], num_15[4], num_14[4], num_13[4], num_12[4],
                       num_11[4], num_10[4], num_9[4], num_8[4], num_7[4],
                       num_6[4], num_5[4], num_4[4], num_3[4], num_2[4],
                       num_1[4], num_0[4]};
assign wallce_cin5 = wallce_cout4;
WallceTree_1bit wallce_inst5 (
    .src(wallce_src5),
    .cin(wallce_cin5),
    .sum(wallce_sum5),
    .cout(wallce_cout5),
    .c(wallce_c5)
  );

wire [16:0]wallce_src6;
wire [14:0]wallce_cin6;
wire wallce_sum6;
wire [14:0]wallce_cout6;
wire wallce_c6;
assign wallce_src6 = {num_16[5], num_15[5], num_14[5], num_13[5], num_12[5],
                       num_11[5], num_10[5], num_9[5], num_8[5], num_7[5],
                       num_6[5], num_5[5], num_4[5], num_3[5], num_2[5],
                       num_1[5], num_0[5]};
assign wallce_cin6 = wallce_cout5;
WallceTree_1bit wallce_inst6 (
    .src(wallce_src6),
    .cin(wallce_cin6),
    .sum(wallce_sum6),
    .cout(wallce_cout6),
    .c(wallce_c6)
  );

wire [16:0]wallce_src7;
wire [14:0]wallce_cin7;
wire wallce_sum7;
wire [14:0]wallce_cout7;
wire wallce_c7;
assign wallce_src7 = {num_16[6], num_15[6], num_14[6], num_13[6], num_12[6],
                       num_11[6], num_10[6], num_9[6], num_8[6], num_7[6],
                       num_6[6], num_5[6], num_4[6], num_3[6], num_2[6],
                       num_1[6], num_0[6]};
assign wallce_cin7 = wallce_cout6;
WallceTree_1bit wallce_inst7 (
    .src(wallce_src7),
    .cin(wallce_cin7),
    .sum(wallce_sum7),
    .cout(wallce_cout7),
    .c(wallce_c7)
  );


wire [16:0]wallce_src8;
wire [14:0]wallce_cin8;
wire wallce_sum8;
wire [14:0]wallce_cout8;
wire wallce_c8;
assign wallce_src8 = {num_16[7], num_15[7], num_14[7], num_13[7], num_12[7],
                       num_11[7], num_10[7], num_9[7], num_8[7], num_7[7],
                       num_6[7], num_5[7], num_4[7], num_3[7], num_2[7],
                       num_1[7], num_0[7]};
assign wallce_cin8 = wallce_cout7;
WallceTree_1bit wallce_inst8 (
    .src(wallce_src8),
    .cin(wallce_cin8),
    .sum(wallce_sum8),
    .cout(wallce_cout8),
    .c(wallce_c8)
  );

wire [16:0]wallce_src9;
wire [14:0]wallce_cin9;
wire wallce_sum9;
wire [14:0]wallce_cout9;
wire wallce_c9;
assign wallce_src9 = {num_16[8], num_15[8], num_14[8], num_13[8], num_12[8],
                       num_11[8], num_10[8], num_9[8], num_8[8], num_7[8],
                       num_6[8], num_5[8], num_4[8], num_3[8], num_2[8],
                       num_1[8], num_0[8]};
assign wallce_cin9 = wallce_cout8;
WallceTree_1bit wallce_inst9 (
    .src(wallce_src9),
    .cin(wallce_cin9),
    .sum(wallce_sum9),
    .cout(wallce_cout9),
    .c(wallce_c9)
  );

wire [16:0]wallce_src10;
wire [14:0]wallce_cin10;
wire wallce_sum10;
wire [14:0]wallce_cout10;
wire wallce_c10;
assign wallce_src10 = {num_16[9], num_15[9], num_14[9], num_13[9], num_12[9],
                       num_11[9], num_10[9], num_9[9], num_8[9], num_7[9],
                       num_6[9], num_5[9], num_4[9], num_3[9], num_2[9],
                       num_1[9], num_0[9]};
assign wallce_cin10 = wallce_cout9;
WallceTree_1bit wallce_inst10 (
    .src(wallce_src10),
    .cin(wallce_cin10),
    .sum(wallce_sum10),
    .cout(wallce_cout10),
    .c(wallce_c10)
  );

wire [16:0]wallce_src11;
wire [14:0]wallce_cin11;
wire wallce_sum11;
wire [14:0]wallce_cout11;
wire wallce_c11;
assign wallce_src11 = {num_16[10], num_15[10], num_14[10], num_13[10], num_12[10],
                       num_11[10], num_10[10], num_9[10], num_8[10], num_7[10],
                       num_6[10], num_5[10], num_4[10], num_3[10], num_2[10],
                       num_1[10], num_0[10]};
assign wallce_cin11 = wallce_cout10;
WallceTree_1bit wallce_inst11 (
    .src(wallce_src11),
    .cin(wallce_cin11),
    .sum(wallce_sum11),
    .cout(wallce_cout11),
    .c(wallce_c11)
  );

wire [16:0]wallce_src12;
wire [14:0]wallce_cin12;
wire wallce_sum12;
wire [14:0]wallce_cout12;
wire wallce_c12;
assign wallce_src12 = {num_16[11], num_15[11], num_14[11], num_13[11], num_12[11],
                       num_11[11], num_10[11], num_9[11], num_8[11], num_7[11],
                       num_6[11], num_5[11], num_4[11], num_3[11], num_2[11],
                       num_1[11], num_0[11]}; 
assign wallce_cin12 = wallce_cout11;
WallceTree_1bit wallce_inst12 (
    .src(wallce_src12),
    .cin(wallce_cin12),
    .sum(wallce_sum12),
    .cout(wallce_cout12),
    .c(wallce_c12)
  );

wire [16:0]wallce_src13;
wire [14:0]wallce_cin13;
wire wallce_sum13;
wire [14:0]wallce_cout13;
wire wallce_c13;
assign wallce_src13 = {num_16[12], num_15[12], num_14[12], num_13[12], num_12[12],
                       num_11[12], num_10[12], num_9[12], num_8[12], num_7[12],
                       num_6[12], num_5[12], num_4[12], num_3[12], num_2[12],
                       num_1[12], num_0[12]};
assign wallce_cin13 = wallce_cout12;
WallceTree_1bit wallce_inst13 (
    .src(wallce_src13),
    .cin(wallce_cin13),
    .sum(wallce_sum13),
    .cout(wallce_cout13),
    .c(wallce_c13)
  );


wire [16:0]wallce_src14;
wire [14:0]wallce_cin14;
wire wallce_sum14;
wire [14:0]wallce_cout14;
wire wallce_c14;
assign wallce_src14 = {num_16[13], num_15[13], num_14[13], num_13[13], num_12[13],
                       num_11[13], num_10[13], num_9[13], num_8[13], num_7[13],
                       num_6[13], num_5[13], num_4[13], num_3[13], num_2[13],
                      num_1[13], num_0[13]};
assign wallce_cin14 = wallce_cout13;
WallceTree_1bit wallce_inst14 (
    .src(wallce_src14),
    .cin(wallce_cin14),
    .sum(wallce_sum14),
    .cout(wallce_cout14),
    .c(wallce_c14)
  );

wire [16:0]wallce_src15;
wire [14:0]wallce_cin15;
wire wallce_sum15;
wire [14:0]wallce_cout15;
wire wallce_c15;
assign wallce_src15 = {num_16[14], num_15[14], num_14[14], num_13[14], num_12[14],
                       num_11[14], num_10[14], num_9[14], num_8[14], num_7[14],
                       num_6[14], num_5[14], num_4[14], num_3[14], num_2[14],
                       num_1[14], num_0[14]};
assign wallce_cin15 = wallce_cout14;
WallceTree_1bit wallce_inst15 (
    .src(wallce_src15),
    .cin(wallce_cin15),
    .sum(wallce_sum15),
    .cout(wallce_cout15),
    .c(wallce_c15)
  );
wire [16:0]wallce_src16;
wire [14:0]wallce_cin16;
wire wallce_sum16;
wire [14:0]wallce_cout16;
wire wallce_c16;
assign wallce_src16 = {num_16[15], num_15[15], num_14[15], num_13[15], num_12[15],
                       num_11[15], num_10[15], num_9[15], num_8[15], num_7[15],
                       num_6[15], num_5[15], num_4[15], num_3[15], num_2[15],
                       num_1[15], num_0[15]};
assign wallce_cin16 = wallce_cout15;
WallceTree_1bit wallce_inst16 (
    .src(wallce_src16),
    .cin(wallce_cin16),
    .sum(wallce_sum16),
    .cout(wallce_cout16),
    .c(wallce_c16)
  );

wire [16:0]wallce_src17;
wire [14:0]wallce_cin17;
wire wallce_sum17;
wire [14:0]wallce_cout17;
wire wallce_c17;
assign wallce_src17 = {num_16[16], num_15[16], num_14[16], num_13[16], num_12[16],
                       num_11[16], num_10[16], num_9[16], num_8[16], num_7[16],
                       num_6[16], num_5[16], num_4[16], num_3[16], num_2[16],
                       num_1[16], num_0[16]};
assign wallce_cin17 = wallce_cout16;
WallceTree_1bit wallce_inst17 (
    .src(wallce_src17),
    .cin(wallce_cin17),
    .sum(wallce_sum17),
    .cout(wallce_cout17),
    .c(wallce_c17)
  );

wire [16:0]wallce_src18;
wire [14:0]wallce_cin18;
wire wallce_sum18;
wire [14:0]wallce_cout18;
wire wallce_c18;
assign wallce_src18 = {num_16[17], num_15[17], num_14[17], num_13[17], num_12[17],
                       num_11[17], num_10[17], num_9[17], num_8[17], num_7[17],
                       num_6[17], num_5[17], num_4[17], num_3[17], num_2[17],
                       num_1[17], num_0[17]};
assign wallce_cin18 = wallce_cout17;
WallceTree_1bit wallce_inst18 (
    .src(wallce_src18),
    .cin(wallce_cin18),
    .sum(wallce_sum18),
    .cout(wallce_cout18),
    .c(wallce_c18)
  );
  
wire [16:0]wallce_src19;
wire [14:0]wallce_cin19;
wire wallce_sum19;
wire [14:0]wallce_cout19;
wire wallce_c19;
assign wallce_src19 = {num_16[18], num_15[18], num_14[18], num_13[18], num_12[18],
                       num_11[18], num_10[18], num_9[18], num_8[18], num_7[18],
                       num_6[18], num_5[18], num_4[18], num_3[18], num_2[18],
                       num_1[18], num_0[18]};
assign wallce_cin19 = wallce_cout18;
WallceTree_1bit wallce_inst19 (
    .src(wallce_src19),
    .cin(wallce_cin19),
    .sum(wallce_sum19),
    .cout(wallce_cout19),
    .c(wallce_c19)
  );

wire [16:0]wallce_src20;
wire [14:0]wallce_cin20;
wire wallce_sum20;
wire [14:0]wallce_cout20;
wire wallce_c20;
assign wallce_src20 = {num_16[19], num_15[19], num_14[19], num_13[19], num_12[19],
                        num_11[19], num_10[19], num_9[19], num_8[19], num_7[19],
                        num_6[19], num_5[19], num_4[19], num_3[19], num_2[19],
                        num_1[19], num_0[19]};
assign wallce_cin20 = wallce_cout19;
WallceTree_1bit wallce_inst20 (
    .src(wallce_src20),
    .cin(wallce_cin20),
    .sum(wallce_sum20),
    .cout(wallce_cout20),
    .c(wallce_c20)
  );  

wire [16:0]wallce_src21;
wire [14:0]wallce_cin21;
wire wallce_sum21;
wire [14:0]wallce_cout21;
wire wallce_c21;
assign wallce_src21 = {num_16[20], num_15[20], num_14[20], num_13[20], num_12[20],
                        num_11[20], num_10[20], num_9[20], num_8[20], num_7[20],
                        num_6[20], num_5[20], num_4[20], num_3[20], num_2[20],
                        num_1[20], num_0[20]};
assign wallce_cin21 = wallce_cout20;
WallceTree_1bit wallce_inst21 (
    .src(wallce_src21),
    .cin(wallce_cin21),
    .sum(wallce_sum21),
    .cout(wallce_cout21),
    .c(wallce_c21)
  );

wire [16:0]wallce_src22;
wire [14:0]wallce_cin22;
wire wallce_sum22;
wire [14:0]wallce_cout22;
wire wallce_c22;
assign wallce_src22 = {num_16[21], num_15[21], num_14[21], num_13[21], num_12[21],
                        num_11[21], num_10[21], num_9[21], num_8[21], num_7[21],
                        num_6[21], num_5[21], num_4[21], num_3[21], num_2[21],
                        num_1[21], num_0[21]};
assign wallce_cin22 = wallce_cout21;
WallceTree_1bit wallce_inst22 (
    .src(wallce_src22),
    .cin(wallce_cin22),
    .sum(wallce_sum22),
    .cout(wallce_cout22),
    .c(wallce_c22)
  );

wire [16:0]wallce_src23;
wire [14:0]wallce_cin23;
wire wallce_sum23;
wire [14:0]wallce_cout23;
wire wallce_c23;
assign wallce_src23 = {num_16[22], num_15[22], num_14[22], num_13[22], num_12[22],
                        num_11[22], num_10[22], num_9[22], num_8[22], num_7[22],
                        num_6[22], num_5[22], num_4[22], num_3[22], num_2[22],
                        num_1[22], num_0[22]};
assign wallce_cin23 = wallce_cout22;
WallceTree_1bit wallce_inst23 (
    .src(wallce_src23),
    .cin(wallce_cin23),
    .sum(wallce_sum23),
    .cout(wallce_cout23),
    .c(wallce_c23)
  );

wire [16:0]wallce_src24;
wire [14:0]wallce_cin24;
wire wallce_sum24;
wire [14:0]wallce_cout24;
wire wallce_c24;
assign wallce_src24 = {num_16[23], num_15[23], num_14[23], num_13[23], num_12[23],
                        num_11[23], num_10[23], num_9[23], num_8[23], num_7[23],
                        num_6[23], num_5[23], num_4[23], num_3[23], num_2[23],  
                        num_1[23], num_0[23]};
assign wallce_cin24 = wallce_cout23;
WallceTree_1bit wallce_inst24 (
    .src(wallce_src24),
    .cin(wallce_cin24),
    .sum(wallce_sum24),
    .cout(wallce_cout24),
    .c(wallce_c24)
  );

wire [16:0]wallce_src25;
wire [14:0]wallce_cin25;
wire wallce_sum25;
wire [14:0]wallce_cout25;
wire wallce_c25;
assign wallce_src25 = {num_16[24], num_15[24], num_14[24], num_13[24], num_12[24],  
                        num_11[24], num_10[24], num_9[24], num_8[24], num_7[24],
                        num_6[24], num_5[24], num_4[24], num_3[24], num_2[24],
                        num_1[24], num_0[24]};
assign wallce_cin25 = wallce_cout24;
WallceTree_1bit wallce_inst25 (
    .src(wallce_src25),
    .cin(wallce_cin25),
    .sum(wallce_sum25),
    .cout(wallce_cout25),
    .c(wallce_c25)
  );
wire [16:0]wallce_src26;
wire [14:0]wallce_cin26;
wire wallce_sum26;
wire [14:0]wallce_cout26;
wire wallce_c26;
assign wallce_src26 = {num_16[25], num_15[25], num_14[25], num_13[25], num_12[25],
                        num_11[25], num_10[25], num_9[25], num_8[25], num_7[25],
                        num_6[25], num_5[25], num_4[25], num_3[25], num_2[25],
                        num_1[25], num_0[25]};
assign wallce_cin26 = wallce_cout25;
WallceTree_1bit wallce_inst26 (
    .src(wallce_src26),
    .cin(wallce_cin26),
    .sum(wallce_sum26),
    .cout(wallce_cout26),
    .c(wallce_c26)
  );
  
wire [16:0]wallce_src27;
wire [14:0]wallce_cin27;
wire wallce_sum27;
wire [14:0]wallce_cout27;
wire wallce_c27;
assign wallce_src27 = {num_16[26], num_15[26], num_14[26], num_13[26], num_12[26],
                        num_11[26], num_10[26], num_9[26], num_8[26], num_7[26],
                        num_6[26], num_5[26], num_4[26], num_3[26], num_2[26],
                        num_1[26], num_0[26]};
assign wallce_cin27 = wallce_cout26;
WallceTree_1bit wallce_inst27 (
    .src(wallce_src27),
    .cin(wallce_cin27),
    .sum(wallce_sum27),
    .cout(wallce_cout27),
    .c(wallce_c27)
  );

wire [16:0]wallce_src28;
wire [14:0]wallce_cin28;
wire wallce_sum28;
wire [14:0]wallce_cout28;
wire wallce_c28;
assign wallce_src28 = {num_16[27], num_15[27], num_14[27], num_13[27], num_12[27],
                        num_11[27], num_10[27], num_9[27], num_8[27], num_7[27],
                        num_6[27], num_5[27], num_4[27], num_3[27], num_2[27],
                        num_1[27], num_0[27]};
assign wallce_cin28 = wallce_cout27;
WallceTree_1bit wallce_inst28 (
    .src(wallce_src28),
    .cin(wallce_cin28),
    .sum(wallce_sum28),
    .cout(wallce_cout28),
    .c(wallce_c28)
  );

wire [16:0]wallce_src29;
wire [14:0]wallce_cin29;
wire wallce_sum29;
wire [14:0]wallce_cout29;
wire wallce_c29;  
assign wallce_src29 = {num_16[28], num_15[28], num_14[28], num_13[28], num_12[28],
                        num_11[28], num_10[28], num_9[28], num_8[28], num_7[28],
                        num_6[28], num_5[28], num_4[28], num_3[28], num_2[28],
                        num_1[28], num_0[28]};
assign wallce_cin29 = wallce_cout28;
WallceTree_1bit wallce_inst29 (
    .src(wallce_src29),
    .cin(wallce_cin29),
    .sum(wallce_sum29),
    .cout(wallce_cout29),
    .c(wallce_c29)
  );

wire [16:0]wallce_src30;
wire [14:0]wallce_cin30;
wire wallce_sum30;
wire [14:0]wallce_cout30;
wire wallce_c30;
assign wallce_src30 = {num_16[29], num_15[29], num_14[29], num_13[29], num_12[29],
                        num_11[29], num_10[29], num_9[29], num_8[29], num_7[29],
                        num_6[29], num_5[29], num_4[29], num_3[29], num_2[29],
                        num_1[29], num_0[29]};
assign wallce_cin30 = wallce_cout29;
WallceTree_1bit wallce_inst30 (
    .src(wallce_src30),
    .cin(wallce_cin30),
    .sum(wallce_sum30),
    .cout(wallce_cout30),
    .c(wallce_c30)
  );
wire [16:0]wallce_src31;
wire [14:0]wallce_cin31;
wire wallce_sum31;
wire [14:0]wallce_cout31;
wire wallce_c31;
assign wallce_src31 = {num_16[30], num_15[30], num_14[30], num_13[30], num_12[30],
                        num_11[30], num_10[30], num_9[30], num_8[30], num_7[30],  
                        num_6[30], num_5[30], num_4[30], num_3[30], num_2[30],
                        num_1[30], num_0[30]};
assign wallce_cin31 = wallce_cout30;
WallceTree_1bit wallce_inst31 (
    .src(wallce_src31),
    .cin(wallce_cin31),
    .sum(wallce_sum31),
    .cout(wallce_cout31),
    .c(wallce_c31)
  );

wire [16:0]wallce_src32;
wire [14:0]wallce_cin32;
wire wallce_sum32;
wire [14:0]wallce_cout32;
wire wallce_c32;
assign wallce_src32 = {num_16[31], num_15[31], num_14[31], num_13[31], num_12[31],
                        num_11[31], num_10[31], num_9[31], num_8[31], num_7[31],
                        num_6[31], num_5[31], num_4[31], num_3[31], num_2[31],
                        num_1[31], num_0[31]};
assign wallce_cin32 = wallce_cout31;
WallceTree_1bit wallce_inst32 (
    .src(wallce_src32),
    .cin(wallce_cin32),
    .sum(wallce_sum32),
    .cout(wallce_cout32),
    .c(wallce_c32)
  );

  wire [16:0]wallce_src33;
  wire [14:0]wallce_cin33;
  wire wallce_sum33;
  wire [14:0]wallce_cout33;
  wire wallce_c33;
  assign wallce_src33 = {num_16[32], num_15[32], num_14[32], num_13[32], num_12[32],
                        num_11[32], num_10[32], num_9[32], num_8[32], num_7[32],
                        num_6[32], num_5[32], num_4[32], num_3[32], num_2[32],
                        num_1[32], num_0[32]};
  assign wallce_cin33 = wallce_cout32;
  WallceTree_1bit wallce_inst33 (
    .src(wallce_src33),
    .cin(wallce_cin33),
    .sum(wallce_sum33),
    .cout(wallce_cout33),
    .c(wallce_c33)
  );  

  wire [16:0]wallce_src34;
  wire [14:0]wallce_cin34;
  wire wallce_sum34;
  wire [14:0]wallce_cout34;
  wire wallce_c34;
  assign wallce_src34 = {num_16[33], num_15[33], num_14[33], num_13[33], num_12[33],
                        num_11[33], num_10[33], num_9[33], num_8[33], num_7[33],
                        num_6[33], num_5[33], num_4[33], num_3[33], num_2[33],
                        num_1[33], num_0[33]};
  assign wallce_cin34 = wallce_cout33;
  WallceTree_1bit wallce_inst34 (
    .src(wallce_src34),
    .cin(wallce_cin34),
    .sum(wallce_sum34),
    .cout(wallce_cout34),
    .c(wallce_c34)
  );

  wire [16:0]wallce_src35;
  wire [14:0]wallce_cin35;
  wire wallce_sum35;
  wire [14:0]wallce_cout35;
  wire wallce_c35;
  assign wallce_src35 = {num_16[34], num_15[34], num_14[34], num_13[34], num_12[34],
                        num_11[34], num_10[34], num_9[34], num_8[34], num_7[34],
                        num_6[34], num_5[34], num_4[34], num_3[34], num_2[34],
                        num_1[34], num_0[34]};          
  assign wallce_cin35 = wallce_cout34;
  WallceTree_1bit wallce_inst35 (
    .src(wallce_src35),
    .cin(wallce_cin35),
    .sum(wallce_sum35),
    .cout(wallce_cout35), 
    .c(wallce_c35)
  );
wire [16:0]wallce_src36;
wire [14:0]wallce_cin36;
wire wallce_sum36;
wire [14:0]wallce_cout36;
wire wallce_c36;
assign wallce_src36 = {num_16[35], num_15[35], num_14[35], num_13[35], num_12[35],
                        num_11[35], num_10[35], num_9[35], num_8[35], num_7[35],
                        num_6[35], num_5[35], num_4[35], num_3[35], num_2[35],
                        num_1[35], num_0[35]};
assign wallce_cin36 = wallce_cout35;
WallceTree_1bit wallce_inst36 (
    .src(wallce_src36),
    .cin(wallce_cin36),
    .sum(wallce_sum36),
    .cout(wallce_cout36),
    .c(wallce_c36)
  );  

wire [16:0]wallce_src37;
wire [14:0]wallce_cin37;
wire wallce_sum37;
wire [14:0]wallce_cout37;
wire wallce_c37;
assign wallce_src37 = {num_16[36], num_15[36], num_14[36], num_13[36], num_12[36],
                        num_11[36], num_10[36], num_9[36], num_8[36], num_7[36],
                        num_6[36], num_5[36], num_4[36], num_3[36], num_2[36],
                        num_1[36], num_0[36]};
assign wallce_cin37 = wallce_cout36;
WallceTree_1bit wallce_inst37 (
    .src(wallce_src37),
    .cin(wallce_cin37),
    .sum(wallce_sum37),
    .cout(wallce_cout37),
    .c(wallce_c37)
  );

wire [16:0]wallce_src38;
wire [14:0]wallce_cin38;
wire wallce_sum38;  
wire [14:0]wallce_cout38;
wire wallce_c38;
assign wallce_src38 = {num_16[37], num_15[37], num_14[37], num_13[37], num_12[37],
                        num_11[37], num_10[37], num_9[37], num_8[37], num_7[37],
                        num_6[37], num_5[37], num_4[37], num_3[37], num_2[37],
                        num_1[37], num_0[37]};  
assign wallce_cin38 = wallce_cout37;
WallceTree_1bit wallce_inst38 (
    .src(wallce_src38),
    .cin(wallce_cin38),
    .sum(wallce_sum38),
    .cout(wallce_cout38),
    .c(wallce_c38)
  );
wire [16:0]wallce_src39;
wire [14:0]wallce_cin39;
wire wallce_sum39;
wire [14:0]wallce_cout39;
wire wallce_c39;
assign wallce_src39 = {num_16[38], num_15[38], num_14[38], num_13[38], num_12[38],
                        num_11[38], num_10[38], num_9[38], num_8[38], num_7[38],
                        num_6[38], num_5[38], num_4[38], num_3[38], num_2[38],
                        num_1[38], num_0[38]};    

assign wallce_cin39 = wallce_cout38;  
WallceTree_1bit wallce_inst39 (
    .src(wallce_src39),
    .cin(wallce_cin39),
    .sum(wallce_sum39),
    .cout(wallce_cout39),
    .c(wallce_c39)
  );

wire [16:0]wallce_src40;
wire [14:0]wallce_cin40;
wire wallce_sum40;
wire [14:0]wallce_cout40;
wire wallce_c40;
assign wallce_src40 = {num_16[39], num_15[39], num_14[39], num_13[39], num_12[39],
                        num_11[39], num_10[39], num_9[39], num_8[39], num_7[39],
                        num_6[39], num_5[39], num_4[39], num_3[39], num_2[39],
                        num_1[39], num_0[39]};
assign wallce_cin40 = wallce_cout39;
WallceTree_1bit wallce_inst40 (
    .src(wallce_src40),
    .cin(wallce_cin40),
    .sum(wallce_sum40), 
    .cout(wallce_cout40),
    .c(wallce_c40)
  );
wire [16:0]wallce_src41;
wire [14:0]wallce_cin41;
wire wallce_sum41;
wire [14:0]wallce_cout41;
wire wallce_c41;
assign wallce_src41 = {num_16[40], num_15[40], num_14[40], num_13[40], num_12[40],
                        num_11[40], num_10[40], num_9[40], num_8[40], num_7[40],              
                        num_6[40], num_5[40], num_4[40], num_3[40], num_2[40],
                        num_1[40], num_0[40]};
assign wallce_cin41 = wallce_cout40;
WallceTree_1bit wallce_inst41 (
    .src(wallce_src41),
    .cin(wallce_cin41),
    .sum(wallce_sum41),
    .cout(wallce_cout41),
    .c(wallce_c41)
  );

wire [16:0]wallce_src42;
wire [14:0]wallce_cin42;
wire wallce_sum42;
wire [14:0]wallce_cout42;
wire wallce_c42;
assign wallce_src42 = {num_16[41], num_15[41], num_14[41], num_13[41], num_12[41],
                        num_11[41], num_10[41], num_9[41], num_8[41], num_7[41],
                        num_6[41], num_5[41], num_4[41], num_3[41], num_2[41],
                        num_1[41], num_0[41]};
assign wallce_cin42 = wallce_cout41;
WallceTree_1bit wallce_inst42 (
    .src(wallce_src42),
    .cin(wallce_cin42),
    .sum(wallce_sum42),
    .cout(wallce_cout42),
    .c(wallce_c42)
  );

wire [16:0]wallce_src43;
wire [14:0]wallce_cin43;
wire wallce_sum43;
wire [14:0]wallce_cout43;
wire wallce_c43;
assign wallce_src43 = {num_16[42], num_15[42], num_14[42], num_13[42], num_12[42],
                        num_11[42], num_10[42], num_9[42], num_8[42], num_7[42],
                        num_6[42], num_5[42], num_4[42], num_3[42], num_2[42],
                        num_1[42], num_0[42]};            
assign wallce_cin43 = wallce_cout42;
WallceTree_1bit wallce_inst43 (
    .src(wallce_src43),
    .cin(wallce_cin43),
    .sum(wallce_sum43),
    .cout(wallce_cout43),
    .c(wallce_c43)
  );

wire [16:0]wallce_src44;
wire [14:0]wallce_cin44;
wire wallce_sum44;
wire [14:0]wallce_cout44;
wire wallce_c44;
assign wallce_src44 = {num_16[43], num_15[43], num_14[43], num_13[43], num_12[43],
                        num_11[43], num_10[43], num_9[43], num_8[43], num_7[43],
                        num_6[43], num_5[43], num_4[43], num_3[43], num_2[43],
                        num_1[43], num_0[43]};
assign wallce_cin44 = wallce_cout43;
WallceTree_1bit wallce_inst44 (
    .src(wallce_src44),
    .cin(wallce_cin44),
    .sum(wallce_sum44),
    .cout(wallce_cout44),
    .c(wallce_c44)
  );

wire [16:0]wallce_src45;
wire [14:0]wallce_cin45;
wire wallce_sum45;
wire [14:0]wallce_cout45;
wire wallce_c45;
assign wallce_src45 = {num_16[44], num_15[44], num_14[44], num_13[44], num_12[44],
                        num_11[44], num_10[44], num_9[44], num_8[44], num_7[44],
                        num_6[44], num_5[44], num_4[44], num_3[44], num_2[44],
                        num_1[44], num_0[44]};
assign wallce_cin45 = wallce_cout44;
WallceTree_1bit wallce_inst45 (
    .src(wallce_src45),
    .cin(wallce_cin45),
    .sum(wallce_sum45),
    .cout(wallce_cout45),
    .c(wallce_c45)
  );

wire [16:0]wallce_src46;
wire [14:0]wallce_cin46;
wire wallce_sum46;
wire [14:0]wallce_cout46;
wire wallce_c46;
assign wallce_src46 = {num_16[45], num_15[45], num_14[45], num_13[45], num_12[45],
                        num_11[45], num_10[45], num_9[45], num_8[45], num_7[45],
                        num_6[45], num_5[45], num_4[45], num_3[45], num_2[45],
                        num_1[45], num_0[45]};                

assign wallce_cin46 = wallce_cout45;
WallceTree_1bit wallce_inst46 (
    .src(wallce_src46),
    .cin(wallce_cin46),
    .sum(wallce_sum46),
    .cout(wallce_cout46),
    .c(wallce_c46)
  );

wire [16:0]wallce_src47;
wire [14:0]wallce_cin47;
wire wallce_sum47;
wire [14:0]wallce_cout47;
wire wallce_c47;
assign wallce_src47 = {num_16[46], num_15[46], num_14[46], num_13[46], num_12[46],
                        num_11[46], num_10[46], num_9[46], num_8[46], num_7[46],
                        num_6[46], num_5[46], num_4[46], num_3[46], num_2[46],
                        num_1[46], num_0[46]};      
assign wallce_cin47 = wallce_cout46;
WallceTree_1bit wallce_inst47 (
    .src(wallce_src47),
    .cin(wallce_cin47),
    .sum(wallce_sum47),
    .cout(wallce_cout47),
    .c(wallce_c47)
  );

wire [16:0]wallce_src48;
wire [14:0]wallce_cin48;
wire wallce_sum48;
wire [14:0]wallce_cout48;
wire wallce_c48;
assign wallce_src48 = {num_16[47], num_15[47], num_14[47], num_13[47], num_12[47],
                        num_11[47], num_10[47], num_9[47], num_8[47], num_7[47],
                        num_6[47], num_5[47], num_4[47], num_3[47], num_2[47],
                        num_1[47], num_0[47]};
assign wallce_cin48 = wallce_cout47;
WallceTree_1bit wallce_inst48 ( 
    .src(wallce_src48),
    .cin(wallce_cin48),
    .sum(wallce_sum48),
    .cout(wallce_cout48),
    .c(wallce_c48)
  );

wire [16:0]wallce_src49;
wire [14:0]wallce_cin49;
wire wallce_sum49;
wire [14:0]wallce_cout49;
wire wallce_c49;
assign wallce_src49 = {num_16[48], num_15[48], num_14[48], num_13[48], num_12[48],
                        num_11[48], num_10[48], num_9[48], num_8[48], num_7[48],
                        num_6[48], num_5[48], num_4[48], num_3[48], num_2[48],
                        num_1[48], num_0[48]};
assign wallce_cin49 = wallce_cout48;
WallceTree_1bit wallce_inst49 (
    .src(wallce_src49),
    .cin(wallce_cin49),
    .sum(wallce_sum49),
    .cout(wallce_cout49),
    .c(wallce_c49)
  );

wire [16:0]wallce_src50;
wire [14:0]wallce_cin50;
wire wallce_sum50;
wire [14:0]wallce_cout50;
wire wallce_c50;
assign wallce_src50 = {num_16[49], num_15[49], num_14[49], num_13[49], num_12[49],
                        num_11[49], num_10[49], num_9[49], num_8[49], num_7[49],
                        num_6[49], num_5[49], num_4[49], num_3[49], num_2[49],
                        num_1[49], num_0[49]};            
assign wallce_cin50 = wallce_cout49;
WallceTree_1bit wallce_inst50 (
    .src(wallce_src50),
    .cin(wallce_cin50),
    .sum(wallce_sum50),
    .cout(wallce_cout50),
    .c(wallce_c50)
  );
wire [16:0]wallce_src51;
wire [14:0]wallce_cin51;
wire wallce_sum51;
wire [14:0]wallce_cout51;
wire wallce_c51;
assign wallce_src51 = {num_16[50], num_15[50], num_14[50], num_13[50], num_12[50],
                        num_11[50], num_10[50], num_9[50], num_8[50], num_7[50],
                        num_6[50], num_5[50], num_4[50], num_3[50], num_2[50],
                        num_1[50], num_0[50]};
assign wallce_cin51 = wallce_cout50;
WallceTree_1bit wallce_inst51 (
    .src(wallce_src51),
    .cin(wallce_cin51),
    .sum(wallce_sum51),
    .cout(wallce_cout51),
    .c(wallce_c51)  
  );

wire [16:0]wallce_src52;
wire [14:0]wallce_cin52;
wire wallce_sum52;
wire [14:0]wallce_cout52;
wire wallce_c52;
assign wallce_src52 = {num_16[51], num_15[51], num_14[51], num_13[51], num_12[51],
                        num_11[51], num_10[51], num_9[51], num_8[51], num_7[51],
                        num_6[51], num_5[51], num_4[51], num_3[51], num_2[51],
                        num_1[51], num_0[51]};
assign wallce_cin52 = wallce_cout51;
WallceTree_1bit wallce_inst52 (
    .src(wallce_src52),
    .cin(wallce_cin52),
    .sum(wallce_sum52), 
    .cout(wallce_cout52),
    .c(wallce_c52)
  );
wire [16:0]wallce_src53;
wire [14:0]wallce_cin53;
wire wallce_sum53;
wire [14:0]wallce_cout53;
wire wallce_c53;
assign wallce_src53 = {num_16[52], num_15[52], num_14[52], num_13[52], num_12[52],
                        num_11[52], num_10[52], num_9[52], num_8[52], num_7[52],
                        num_6[52], num_5[52], num_4[52], num_3[52], num_2[52],
                        num_1[52], num_0[52]};
assign wallce_cin53 = wallce_cout52;
WallceTree_1bit wallce_inst53 (
    .src(wallce_src53),
    .cin(wallce_cin53),
    .sum(wallce_sum53),
    .cout(wallce_cout53),
    .c(wallce_c53)
  );  

wire [16:0]wallce_src54;
wire [14:0]wallce_cin54;
wire wallce_sum54;
wire [14:0]wallce_cout54;
wire wallce_c54;
assign wallce_src54 = {num_16[53], num_15[53], num_14[53], num_13[53], num_12[53],
                        num_11[53], num_10[53], num_9[53], num_8[53], num_7[53],
                        num_6[53], num_5[53], num_4[53], num_3[53], num_2[53],
                        num_1[53], num_0[53]};
assign wallce_cin54 = wallce_cout53;
WallceTree_1bit wallce_inst54 (
    .src(wallce_src54),
    .cin(wallce_cin54),
    .sum(wallce_sum54),
    .cout(wallce_cout54),
    .c(wallce_c54)
  );

wire [16:0]wallce_src55;
wire [14:0]wallce_cin55;
wire wallce_sum55;
wire [14:0]wallce_cout55;
wire wallce_c55;
assign wallce_src55 = {num_16[54], num_15[54], num_14[54], num_13[54], num_12[54],
                        num_11[54], num_10[54], num_9[54], num_8[54], num_7[54],
                        num_6[54], num_5[54], num_4[54], num_3[54], num_2[54],
                        num_1[54], num_0[54]};
assign wallce_cin55 = wallce_cout54;
WallceTree_1bit wallce_inst55 (
    .src(wallce_src55),
    .cin(wallce_cin55),
    .sum(wallce_sum55),
    .cout(wallce_cout55),
    .c(wallce_c55)
  );

wire [16:0]wallce_src56;
wire [14:0]wallce_cin56;
wire wallce_sum56;
wire [14:0]wallce_cout56;
wire wallce_c56;
assign wallce_src56 = {num_16[55], num_15[55], num_14[55], num_13[55], num_12[55],
                        num_11[55], num_10[55], num_9[55], num_8[55], num_7[55],
                        num_6[55], num_5[55], num_4[55], num_3[55], num_2[55],
                        num_1[55], num_0[55]};
assign wallce_cin56 = wallce_cout55;
WallceTree_1bit wallce_inst56 (
    .src(wallce_src56),
    .cin(wallce_cin56),
    .sum(wallce_sum56),
    .cout(wallce_cout56),
    .c(wallce_c56)
  );

wire [16:0]wallce_src57;
wire [14:0]wallce_cin57;
wire wallce_sum57;
wire [14:0]wallce_cout57;
wire wallce_c57;
assign wallce_src57 = {num_16[56], num_15[56], num_14[56], num_13[56], num_12[56],
                        num_11[56], num_10[56], num_9[56], num_8[56], num_7[56],
                        num_6[56], num_5[56], num_4[56], num_3[56], num_2[56],
                        num_1[56], num_0[56]};
assign wallce_cin57 = wallce_cout56;
WallceTree_1bit wallce_inst57 (
    .src(wallce_src57),
    .cin(wallce_cin57),
    .sum(wallce_sum57),
    .cout(wallce_cout57),
    .c(wallce_c57)
  );

wire [16:0]wallce_src58;
wire [14:0]wallce_cin58;
wire wallce_sum58;
wire [14:0]wallce_cout58;
wire wallce_c58;
assign wallce_src58 = {num_16[57], num_15[57], num_14[57], num_13[57], num_12[57],
                        num_11[57], num_10[57], num_9[57], num_8[57], num_7[57],
                        num_6[57], num_5[57], num_4[57], num_3[57], num_2[57],
                        num_1[57], num_0[57]};
assign wallce_cin58 = wallce_cout57;
WallceTree_1bit wallce_inst58 (
    .src(wallce_src58),
    .cin(wallce_cin58),
    .sum(wallce_sum58),
    .cout(wallce_cout58),
    .c(wallce_c58)
  );
wire [16:0]wallce_src59;
wire [14:0]wallce_cin59;
wire wallce_sum59;
wire [14:0]wallce_cout59;
wire wallce_c59;
assign wallce_src59 = {num_16[58], num_15[58], num_14[58], num_13[58], num_12[58],
                        num_11[58], num_10[58], num_9[58], num_8[58], num_7[58],
                        num_6[58], num_5[58], num_4[58], num_3[58], num_2[58],
                        num_1[58], num_0[58]};
assign wallce_cin59 = wallce_cout58;
WallceTree_1bit wallce_inst59 (
    .src(wallce_src59),
    .cin(wallce_cin59),
    .sum(wallce_sum59),
    .cout(wallce_cout59),
    .c(wallce_c59)
  );

wire [16:0]wallce_src60;
wire [14:0]wallce_cin60;
wire wallce_sum60;
wire [14:0]wallce_cout60;
wire wallce_c60;
assign wallce_src60 = {num_16[59], num_15[59], num_14[59], num_13[59], num_12[59],
                        num_11[59], num_10[59], num_9[59], num_8[59], num_7[59],
                        num_6[59], num_5[59], num_4[59], num_3[59], num_2[59],
                        num_1[59], num_0[59]};                
assign wallce_cin60 = wallce_cout59;
WallceTree_1bit wallce_inst60 (
    .src(wallce_src60),
    .cin(wallce_cin60),
    .sum(wallce_sum60),
    .cout(wallce_cout60),
    .c(wallce_c60)
  );

wire [16:0]wallce_src61;
wire [14:0]wallce_cin61;
wire wallce_sum61;
wire [14:0]wallce_cout61;
wire wallce_c61;
assign wallce_src61 = {num_16[60], num_15[60], num_14[60], num_13[60], num_12[60],
                        num_11[60], num_10[60], num_9[60], num_8[60], num_7[60],
                        num_6[60], num_5[60], num_4[60], num_3[60], num_2[60],
                        num_1[60], num_0[60]};
assign wallce_cin61 = wallce_cout60;
WallceTree_1bit wallce_inst61 (
    .src(wallce_src61),
    .cin(wallce_cin61),
    .sum(wallce_sum61),
    .cout(wallce_cout61),
    .c(wallce_c61)
  );

wire [16:0]wallce_src62;
wire [14:0]wallce_cin62;
wire wallce_sum62;
wire [14:0]wallce_cout62;
wire wallce_c62;
assign wallce_src62 = {num_16[61], num_15[61], num_14[61], num_13[61], num_12[61],
                        num_11[61], num_10[61], num_9[61], num_8[61], num_7[61],
                        num_6[61], num_5[61], num_4[61], num_3[61], num_2[61],
                        num_1[61], num_0[61]};
assign wallce_cin62 = wallce_cout61;
WallceTree_1bit wallce_inst62 (
    .src(wallce_src62),
    .cin(wallce_cin62),
    .sum(wallce_sum62),
    .cout(wallce_cout62),
    .c(wallce_c62)
  );

wire [16:0]wallce_src63;
wire [14:0]wallce_cin63;
wire wallce_sum63;  
wire [14:0]wallce_cout63;
wire wallce_c63;
assign wallce_src63 = {num_16[62], num_15[62], num_14[62], num_13[62], num_12[62],
                        num_11[62], num_10[62], num_9[62], num_8[62], num_7[62],
                        num_6[62], num_5[62], num_4[62], num_3[62], num_2[62],
                        num_1[62], num_0[62]};
assign wallce_cin63 = wallce_cout62;
WallceTree_1bit wallce_inst63 (
    .src(wallce_src63),
    .cin(wallce_cin63),
    .sum(wallce_sum63),
    .cout(wallce_cout63),
    .c(wallce_c63)
  );
wire [16:0]wallce_src64;
wire [14:0]wallce_cin64;
wire wallce_sum64;
wire [14:0]wallce_cout64;
wire wallce_c64;
assign wallce_src64 = {num_16[63], num_15[63], num_14[63], num_13[63], num_12[63],
                        num_11[63], num_10[63], num_9[63], num_8[63], num_7[63],
                        num_6[63], num_5[63], num_4[63], num_3[63], num_2[63],
                        num_1[63], num_0[63]};
assign wallce_cin64 = wallce_cout63;
WallceTree_1bit wallce_inst64 (
    .src(wallce_src64),
    .cin(wallce_cin64),
    .sum(wallce_sum64),
    .cout(wallce_cout64),
    .c(wallce_c64)
  );

reg final_cin;
reg [63:0]final_src1;
reg [63:0]final_src2;
wire [63:0]final_result;
reg final_h_l;

always @(posedge clk ) begin
  if(!rstn)begin
    final_cin <= 1'b0;
    final_src1 <= 64'b0;
    final_src2 <= 64'b0;

    ready2 <= 1'b0;
  end else begin
    final_cin <= add1[16];
    final_src1 <= {wallce_sum64, wallce_sum63, wallce_sum62, wallce_sum61, wallce_sum60,
                   wallce_sum59, wallce_sum58, wallce_sum57, wallce_sum56, wallce_sum55,
                   wallce_sum54, wallce_sum53, wallce_sum52, wallce_sum51, wallce_sum50,
                   wallce_sum49, wallce_sum48, wallce_sum47, wallce_sum46, wallce_sum45,
                   wallce_sum44, wallce_sum43, wallce_sum42, wallce_sum41, wallce_sum40,
                   wallce_sum39, wallce_sum38, wallce_sum37, wallce_sum36, wallce_sum35,
                   wallce_sum34, wallce_sum33, wallce_sum32, wallce_sum31, wallce_sum30,
                   wallce_sum29, wallce_sum28, wallce_sum27, wallce_sum26, wallce_sum25,
                   wallce_sum24, wallce_sum23, wallce_sum22, wallce_sum21, wallce_sum20,
                   wallce_sum19, wallce_sum18, wallce_sum17, wallce_sum16, wallce_sum15,
                   wallce_sum14, wallce_sum13, wallce_sum12, wallce_sum11, wallce_sum10,
                   wallce_sum9, wallce_sum8, wallce_sum7, wallce_sum6, wallce_sum5,
                   wallce_sum4, wallce_sum3, wallce_sum2, wallce_sum1};
    final_src2 <= {wallce_c63, wallce_c62, wallce_c61, wallce_c60, wallce_c59, 
                    wallce_c58, wallce_c57, wallce_c56, wallce_c55, wallce_c54,
                    wallce_c53, wallce_c52, wallce_c51, wallce_c50, wallce_c49,
                    wallce_c48, wallce_c47, wallce_c46, wallce_c45, wallce_c44,
                    wallce_c43, wallce_c42, wallce_c41, wallce_c40, wallce_c39,
                    wallce_c38, wallce_c37, wallce_c36, wallce_c35, wallce_c34,
                    wallce_c33, wallce_c32, wallce_c31, wallce_c30, wallce_c29,
                    wallce_c28, wallce_c27, wallce_c26, wallce_c25, wallce_c24,
                    wallce_c23, wallce_c22, wallce_c21, wallce_c20, wallce_c19,
                    wallce_c18, wallce_c17, wallce_c16, wallce_c15, wallce_c14,
                    wallce_c13, wallce_c12, wallce_c11, wallce_c10, wallce_c9,
                    wallce_c8, wallce_c7, wallce_c6, wallce_c5, wallce_c4,
                    wallce_c3, wallce_c2, wallce_c1, add1[15]};
    final_h_l <= h_l_temp;

    ready2 <= ready1&(~flush);
  end
end

wire [63:0]c;
wire [63:0]s;
wire [63:0]cin;
assign cin = {63'b0, final_cin};
assign s = final_src1 ^ final_src2 ^ cin;
assign c = (final_src1 & final_src2) | (cin & final_src1) | (cin & final_src2);
assign final_result = s + {c[62:0], 1'b0};

assign res = final_h_l? final_result[63:32] : final_result[31:0];
assign ready = ready2&(~flush);

endmodule
