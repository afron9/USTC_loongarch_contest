`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/09 21:02:34
// Design Name: 
// Module Name: BLevelPAdder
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


module BLevelPAdder(
  input  [31:0] io_src1,
                io_src2,
  input         io_cin,
  output [31:0] io_res,
  output        io_cout
);

  wire        cn_10_0;
  wire        cn_9_2;
  wire        cn_9_1;
  wire        cn_9_0;
  wire        cn_8_2;
  wire        cn_8_1;
  wire        cn_8_0;
  wire [31:0] pi = io_src1 | io_src2;
  wire        _cn_2_T = io_src1[2] & io_src2[2];
  wire        _cn_2_T_2 = io_src1[1] & io_src2[1];
  wire        _cn_2_T_8 = io_src1[0] & io_src2[0];
  wire        g0n =
    io_src1[3] & io_src2[3] | pi[3] & _cn_2_T | pi[3] & pi[2] & _cn_2_T_2 | pi[3] & pi[2]
    & pi[1] & _cn_2_T_8;
  wire        _cn_2_T_18 = io_src1[6] & io_src2[6];
  wire        _cn_2_T_20 = io_src1[5] & io_src2[5];
  wire        _cn_2_T_26 = io_src1[4] & io_src2[4];
  wire        g0n_1 =
    io_src1[7] & io_src2[7] | pi[7] & _cn_2_T_18 | pi[7] & pi[6] & _cn_2_T_20 | pi[7]
    & pi[6] & pi[5] & _cn_2_T_26;
  wire        _cn_2_T_36 = io_src1[10] & io_src2[10];
  wire        _cn_2_T_38 = io_src1[9] & io_src2[9];
  wire        _cn_2_T_44 = io_src1[8] & io_src2[8];
  wire        g0n_2 =
    io_src1[11] & io_src2[11] | pi[11] & _cn_2_T_36 | pi[11] & pi[10] & _cn_2_T_38
    | pi[11] & pi[10] & pi[9] & _cn_2_T_44;
  wire        _cn_2_T_54 = io_src1[14] & io_src2[14];
  wire        _cn_2_T_56 = io_src1[13] & io_src2[13];
  wire        _cn_2_T_62 = io_src1[12] & io_src2[12];
  wire        g0n_3 =
    io_src1[15] & io_src2[15] | pi[15] & _cn_2_T_54 | pi[15] & pi[14] & _cn_2_T_56
    | pi[15] & pi[14] & pi[13] & _cn_2_T_62;
  wire        _cn_2_T_72 = io_src1[18] & io_src2[18];
  wire        _cn_2_T_74 = io_src1[17] & io_src2[17];
  wire        _cn_2_T_80 = io_src1[16] & io_src2[16];
  wire        g0n_4 =
    io_src1[19] & io_src2[19] | pi[19] & _cn_2_T_72 | pi[19] & pi[18] & _cn_2_T_74
    | pi[19] & pi[18] & pi[17] & _cn_2_T_80;
  wire        _cn_2_T_90 = io_src1[22] & io_src2[22];
  wire        _cn_2_T_92 = io_src1[21] & io_src2[21];
  wire        _cn_2_T_98 = io_src1[20] & io_src2[20];
  wire        g0n_5 =
    io_src1[23] & io_src2[23] | pi[23] & _cn_2_T_90 | pi[23] & pi[22] & _cn_2_T_92
    | pi[23] & pi[22] & pi[21] & _cn_2_T_98;
  wire        _cn_2_T_108 = io_src1[26] & io_src2[26];
  wire        _cn_2_T_110 = io_src1[25] & io_src2[25];
  wire        _cn_2_T_116 = io_src1[24] & io_src2[24];
  wire        g0n_6 =
    io_src1[27] & io_src2[27] | pi[27] & _cn_2_T_108 | pi[27] & pi[26] & _cn_2_T_110
    | pi[27] & pi[26] & pi[25] & _cn_2_T_116;
  wire        _cn_2_T_126 = io_src1[30] & io_src2[30];
  wire        _cn_2_T_128 = io_src1[29] & io_src2[29];
  wire        _cn_2_T_134 = io_src1[28] & io_src2[28];
  assign cn_8_0 = g0n | (&(pi[3:0])) & io_cin;
  assign cn_8_1 = g0n_1 | (&(pi[7:4])) & g0n | (&(pi[7:4])) & (&(pi[3:0])) & io_cin;
  assign cn_8_2 =
    g0n_2 | (&(pi[11:8])) & g0n_1 | (&(pi[11:8])) & (&(pi[7:4])) & g0n | (&(pi[11:8]))
    & (&(pi[7:4])) & (&(pi[3:0])) & io_cin;
  assign cn_9_0 = g0n_4 | (&(pi[19:16])) & cn_10_0;
  assign cn_9_1 =
    g0n_5 | (&(pi[23:20])) & g0n_4 | (&(pi[23:20])) & (&(pi[19:16])) & cn_10_0;
  assign cn_9_2 =
    g0n_6 | (&(pi[27:24])) & g0n_5 | (&(pi[27:24])) & (&(pi[23:20])) & g0n_4
    | (&(pi[27:24])) & (&(pi[23:20])) & (&(pi[19:16])) & cn_10_0;
  assign cn_10_0 =
    g0n_3 | (&(pi[15:12])) & g0n_2 | (&(pi[15:12])) & (&(pi[11:8])) & g0n_1
    | (&(pi[15:12])) & (&(pi[11:8])) & (&(pi[7:4])) & g0n
    | (&{&(pi[15:12]), &(pi[11:8]), &(pi[7:4]), &(pi[3:0])}) & io_cin;
  assign io_res =
    io_src1 ^ io_src2
    ^ {_cn_2_T_126 | pi[30] & _cn_2_T_128 | pi[30] & pi[29] & _cn_2_T_134 | pi[30]
         & pi[29] & pi[28] & cn_9_2,
       _cn_2_T_128 | pi[29] & _cn_2_T_134 | pi[29] & pi[28] & cn_9_2,
       _cn_2_T_134 | pi[28] & cn_9_2,
       g0n_6 | (&(pi[27:24])) & cn_9_1,
       _cn_2_T_108 | pi[26] & _cn_2_T_110 | pi[26] & pi[25] & _cn_2_T_116 | pi[26]
         & pi[25] & pi[24] & cn_9_1,
       _cn_2_T_110 | pi[25] & _cn_2_T_116 | pi[25] & pi[24] & cn_9_1,
       _cn_2_T_116 | pi[24] & cn_9_1,
       g0n_5 | (&(pi[23:20])) & cn_9_0,
       _cn_2_T_90 | pi[22] & _cn_2_T_92 | pi[22] & pi[21] & _cn_2_T_98 | pi[22] & pi[21]
         & pi[20] & cn_9_0,
       _cn_2_T_92 | pi[21] & _cn_2_T_98 | pi[21] & pi[20] & cn_9_0,
       _cn_2_T_98 | pi[20] & cn_9_0,
       g0n_4 | (&(pi[19:16])) & cn_10_0,
       _cn_2_T_72 | pi[18] & _cn_2_T_74 | pi[18] & pi[17] & _cn_2_T_80 | pi[18] & pi[17]
         & pi[16] & cn_10_0,
       _cn_2_T_74 | pi[17] & _cn_2_T_80 | pi[17] & pi[16] & cn_10_0,
       _cn_2_T_80 | pi[16] & cn_10_0,
       g0n_3 | (&(pi[15:12])) & cn_8_2,
       _cn_2_T_54 | pi[14] & _cn_2_T_56 | pi[14] & pi[13] & _cn_2_T_62 | pi[14] & pi[13]
         & pi[12] & cn_8_2,
       _cn_2_T_56 | pi[13] & _cn_2_T_62 | pi[13] & pi[12] & cn_8_2,
       _cn_2_T_62 | pi[12] & cn_8_2,
       g0n_2 | (&(pi[11:8])) & cn_8_1,
       _cn_2_T_36 | pi[10] & _cn_2_T_38 | pi[10] & pi[9] & _cn_2_T_44 | pi[10] & pi[9]
         & pi[8] & cn_8_1,
       _cn_2_T_38 | pi[9] & _cn_2_T_44 | pi[9] & pi[8] & cn_8_1,
       _cn_2_T_44 | pi[8] & cn_8_1,
       g0n_1 | (&(pi[7:4])) & cn_8_0,
       _cn_2_T_18 | pi[6] & _cn_2_T_20 | pi[6] & pi[5] & _cn_2_T_26 | pi[6] & pi[5]
         & pi[4] & cn_8_0,
       _cn_2_T_20 | pi[5] & _cn_2_T_26 | pi[5] & pi[4] & cn_8_0,
       _cn_2_T_26 | pi[4] & cn_8_0,
       g0n | (&(pi[3:0])) & io_cin,
       _cn_2_T | pi[2] & _cn_2_T_2 | pi[2] & pi[1] & _cn_2_T_8 | pi[2] & pi[1] & pi[0]
         & io_cin,
       _cn_2_T_2 | pi[1] & _cn_2_T_8 | pi[1] & pi[0] & io_cin,
       _cn_2_T_8 | pi[0] & io_cin,
       io_cin};
  assign io_cout =
    io_src1[31] & io_src2[31] | pi[31] & _cn_2_T_126 | pi[31] & pi[30] & _cn_2_T_128
    | pi[31] & pi[30] & pi[29] & _cn_2_T_134 | (&(pi[31:28])) & cn_9_2;
endmodule

