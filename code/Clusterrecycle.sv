`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/12 17:34:21
// Design Name: 
// Module Name: Clusterrecycle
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


module Clusterrecycle(

input logic valid_0,
input logic valid_1,
input logic valid_2,
input logic valid_3,
input logic valid_4,
input logic valid_5,
input logic valid_6,
input logic valid_7,
input logic valid_8,


input logic instexi_0,
input logic instexi_1,
input logic instexi_2,
input logic instexi_3,
input logic instexi_4,
input logic instexi_5,
input logic instexi_6,
input logic instexi_7,
input logic instexi_8,
output logic recycle_valid,
output logic [8:0] recycle_bits

    );

    logic req_0;
    logic req_1;
    logic req_2;
    logic req_3;
    logic req_4;
    logic req_5;
    logic req_6;
    logic req_7;
    logic req_8;
    assign req_0  = valid_0 & ~instexi_0;
    assign req_1  = valid_1 & ~instexi_1;
    assign req_2  = valid_2 & ~instexi_2;
    assign req_3  = valid_3 & ~instexi_3;
    assign req_4  = valid_4 & ~instexi_4;
    assign req_5  = valid_5 & ~instexi_5;
    assign req_6  = valid_6 & ~instexi_6;
    assign req_7  = valid_7 & ~instexi_7;
    assign req_8  = valid_8 & ~instexi_8;
    assign recycle_bits = req_0 ? 9'b000000001 :
                          req_1 ? 9'b000000010 :
                          req_2 ? 9'b000000100 :
                          req_3 ? 9'b000001000 :
                          req_4 ? 9'b000010000 :
                          req_5 ? 9'b000100000 :
                          req_6 ? 9'b001000000 :
                          req_7 ? 9'b010000000 :
                          req_8 ? 9'b100000000 : 9'b000000000;
    assign recycle_valid = req_0 | req_1 | req_2 | req_3 | req_4 | req_5 | req_6 | req_7 | req_8;
endmodule
