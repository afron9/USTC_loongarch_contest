`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/06/08 21:30:56
// Design Name: 
// Module Name: WallceTree_1bit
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


module WallceTree_1bit(
  input  [16:0] src,
  input  [14:0] cin,
  output        sum,
  output [14:0] cout,
  output        c
);

  wire s_0 = src[1] ^ src[0];
  wire s_1 = src[4] ^ src[3] ^ src[2];
  wire s_2 = src[7] ^ src[6] ^ src[5];
  wire s_3 = src[10] ^ src[9] ^ src[8];
  wire s_4 = src[13] ^ src[12] ^ src[11];
  wire s_5 = src[16] ^ src[15] ^ src[14];
  wire s_6 = cin[0] ^ cin[1] ^ cin[2];
  wire s_7 = cin[3] ^ cin[4] ^ cin[5];
  wire s_8 = s_0 ^ s_1 ^ s_2;
  wire s_9 = s_3 ^ s_4 ^ s_5;
  wire s_10 = cin[6] ^ cin[7] ^ s_6;
  wire s_11 = s_7 ^ s_8 ^ s_9;
  wire s_12 = cin[8] ^ cin[9] ^ cin[10];
  wire s_13 = cin[11] ^ s_10 ^ s_11;
  wire s_14 = cin[12] ^ s_12 ^ s_13;
  assign sum = cin[13] ^ cin[14] ^ s_14;
  assign cout ={cin[12] & s_12 | cin[12] & s_13 | s_12 & s_13,
     cin[11] & s_10 | cin[11] & s_11 | s_10 & s_11,
     cin[8] & cin[9] | cin[8] & cin[10] | cin[9] & cin[10],
     s_7 & s_8 | s_7 & s_9 | s_8 & s_9,
     cin[6] & cin[7] | cin[6] & s_6 | cin[7] & s_6,
     s_3 & s_4 | s_3 & s_5 | s_4 & s_5,
     s_0 & s_1 | s_0 & s_2 | s_1 & s_2,
     cin[3] & cin[4] | cin[3] & cin[5] | cin[4] & cin[5],
     cin[0] & cin[1] | cin[0] & cin[2] | cin[1] & cin[2],
     src[16] & src[15] | src[16] & src[14] | src[15] & src[14],
     src[13] & src[12] | src[13] & src[11] | src[12] & src[11],
     src[10] & src[9] | src[10] & src[8] | src[9] & src[8],
     src[7] & src[6] | src[7] & src[5] | src[6] & src[5],
     src[4] & src[3] | src[4] & src[2] | src[3] & src[2],
     src[1] & src[0]};

    assign c = cin[13] & cin[14] | cin[13] & s_14 | cin[14] & s_14;
endmodule
