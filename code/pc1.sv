`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/05/26 16:40:10
// Design Name: 
// Module Name: pc1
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


module pc1(
    input wire clk,
    input wire reset,
    input wire [31:0] pc_in,
    input wire stall,
    input wire flush,
    input wire miss,
    output reg [31:0] pc_out
    );
    always @(posedge clk) begin
        if(reset | flush) begin
            pc_out <= 32'h00000000;
        end
        else if(stall | miss ) begin
            pc_out <= pc_out; //保持当前值
        end
        else begin
            pc_out <= pc_in; //更新pc值
        end 
    end
endmodule
