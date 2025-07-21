`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/05/26 22:32:14
// Design Name: 
// Module Name: decoder_2_4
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


module decoder_2_4(

    input  wire [ 1:0] in,
    output wire [ 3:0] out
    );
    genvar i;
    generate for (i=0; i<4; i=i+1) begin : gen_for_dec_2_4
        assign out[i] = (in == i);
    end endgenerate
    //转化为独热码
endmodule
