`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/05/26 22:34:31
// Design Name: 
// Module Name: decoder_4_16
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


module decoder_4_16(
input [3:0] in ,
output [15:0] out 
    );

    genvar i;
    generate for (i=0; i<16; i=i+1) begin : gen_for_dec_4_16
        assign out[i] = (in == i);
    end endgenerate
endmodule
