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
    input wire handling_cacop,
    input wire [31:0] pc_in,
    input wire stall,
    input wire flush,
    input wire miss,
    output reg [31:0] pc_out
        , 
    input [31:0] btb_jumpTgt_0,
    input [31:0] btb_jumpTgt_1,
    input [31:0] btb_jumpTgt_2,
    input [31:0] btb_jumpTgt_3,
    output reg [31:0] btb_jumpTgt_0_out,
    output reg [31:0] btb_jumpTgt_1_out,
    output reg [31:0] btb_jumpTgt_2_out,
    output reg [31:0] btb_jumpTgt_3_out,
    input [3:0] pc_validMask,
    output reg [3:0] pc_validMask_out
    );
    always @(posedge clk) begin
        if(reset | flush) begin
            pc_out <= 32'h00000000;
            btb_jumpTgt_0_out <= 32'b0;
            btb_jumpTgt_1_out <= 32'b0;
            btb_jumpTgt_2_out <= 32'b0;
            btb_jumpTgt_3_out <= 32'b0;
            pc_validMask_out <= 4'b1111;
        end
        else if(stall | miss | handling_cacop ) begin
            pc_out <= pc_out; //保持当前值
            
            btb_jumpTgt_0_out <= btb_jumpTgt_0_out;
            btb_jumpTgt_1_out <= btb_jumpTgt_1_out;
            btb_jumpTgt_2_out <= btb_jumpTgt_2_out;
            btb_jumpTgt_3_out <= btb_jumpTgt_3_out;
            pc_validMask_out <= pc_validMask_out; //保持当前值
        end
        else begin
            pc_out <= pc_in; //更新pc值
            
            btb_jumpTgt_0_out <= btb_jumpTgt_0;
            btb_jumpTgt_1_out <= btb_jumpTgt_1;
            btb_jumpTgt_2_out <= btb_jumpTgt_2;
            btb_jumpTgt_3_out <= btb_jumpTgt_3;
            pc_validMask_out <= pc_validMask; //更新pc_validMask
        end 
    end
endmodule
