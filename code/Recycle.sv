`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/11 17:45:41
// Design Name: 
// Module Name: Recycle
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


module Recycle(
    input logic valid_0,
    input logic valid_1,
    input logic valid_2,
    input logic valid_3,
    input logic valid_4,
    input logic exi_0,
    input logic exi_1,
    input logic exi_2,
    input logic exi_3,
    input logic exi_4,
    output logic recycle_valid,
    output logic [4:0] recycle_bits
    );

    logic req_0;
    logic req_1;
    logic req_2;
    logic req_3;
    logic req_4;

    assign req_0  = valid_0 & ~exi_0;
    assign req_1  = valid_1 & ~exi_1;
    assign req_2  = valid_2 & ~exi_2;
    assign req_3  = valid_3 & ~exi_3;
    assign req_4  = valid_4 & ~exi_4;
    
    assign recycle_bits = req_0 ? 5'b00001 :
                                  req_1 ? 5'b00010 :
                                  req_2 ? 5'b00100 :
                                  req_3 ? 5'b01000 :
                                  req_4 ? 5'b10000 : 5'b00000;
    assign recycle_valid = req_0 | req_1 | req_2 | req_3 | req_4;



endmodule
