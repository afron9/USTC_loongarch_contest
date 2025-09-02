`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/05/26 16:04:53
// Design Name: 
// Module Name: npc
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


module npc#(parameter initial_addr_next = 32'h1c000000)(
    input wire clk,
    input wire reset,
    input wire handling_cacop,
    input wire stall,
    input wire miss,  //第一个miss
    input wire [31:0] br_dest,
    input wire [31:0] pre_dest,
    input wire  flush_br,
    input wire flush_pre,
    output reg [31:0] npc

    ,
    input wire [31:0] npc_pr, //前端传来的npc
    input [1:0] pd_predType,
    input wire npc_flush //前端传来的flush信号
    );

    always @(posedge clk) begin
        if(reset) begin
            npc <= initial_addr_next;
        end
        else if(flush_br) begin
            npc <= br_dest;
        end
        else if(flush_pre) begin
            if(&pd_predType)begin 
                npc <= npc_pr;
            end
            else begin
                npc <= pre_dest;
            end
        end
        else if(stall | miss | handling_cacop) begin
            npc <= npc;
        end
        else if(npc_flush)begin
            npc <= npc_pr;
        end
        else begin
            npc <= {npc[31:4], 4'b0} + 32'h00000010;
        end
    end


endmodule
