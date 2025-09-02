`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/05/26 16:29:42
// Design Name: 
// Module Name: pc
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


module pc#(parameter initial_addr = 32'h1bfffff0)(
    input wire clk,
    input wire reset,
    input wire handling_cacop,
    input wire [31:0] npc,
    input wire stall,
    input wire flush,
    input wire miss,
    output reg [31:0] pc,
    output reg inst_req

    , 
    input [31:0] btb_jumpTgt_0,
    input [31:0] btb_jumpTgt_1,
    input [31:0] btb_jumpTgt_2,
    input [31:0] btb_jumpTgt_3,
    output reg [31:0] btb_jumpTgt_0_out,
    output reg [31:0] btb_jumpTgt_1_out,
    output reg [31:0] btb_jumpTgt_2_out,
    output reg [31:0] btb_jumpTgt_3_out,
    input [3:0]pc_validMask,
    output reg [3:0] pc_validMask_out

    );

    always @(posedge clk) begin
        if(reset) begin
            pc <= initial_addr;
            btb_jumpTgt_0_out <= 32'b0;
            btb_jumpTgt_1_out <= 32'b0;
            btb_jumpTgt_2_out <= 32'b0;
            btb_jumpTgt_3_out <= 32'b0;
            pc_validMask_out <= 4'b1111;

        end
        else if(flush) begin
            pc <= 32'h00000000;
            btb_jumpTgt_0_out <= 32'b0;
            btb_jumpTgt_1_out <= 32'b0;
            btb_jumpTgt_2_out <= 32'b0;
            btb_jumpTgt_3_out <= 32'b0;
            pc_validMask_out <= 4'b1111;
        end
        else if(stall | miss | handling_cacop) begin
            pc <= pc;
            btb_jumpTgt_0_out <= btb_jumpTgt_0_out;
            btb_jumpTgt_1_out <= btb_jumpTgt_1_out;
            btb_jumpTgt_2_out <= btb_jumpTgt_2_out;
            btb_jumpTgt_3_out <= btb_jumpTgt_3_out;
            pc_validMask_out <= pc_validMask_out; //���ֵ�ǰֵ
        end
        else begin
            pc <= npc;
            btb_jumpTgt_0_out <= btb_jumpTgt_0;
            btb_jumpTgt_1_out <= btb_jumpTgt_1;
            btb_jumpTgt_2_out <= btb_jumpTgt_2;
            btb_jumpTgt_3_out <= btb_jumpTgt_3;
            pc_validMask_out <= pc_validMask; //����pc_validMask
        end
    end

    
    always @(posedge clk) begin
        if(flush) begin
            inst_req <= 1'b0;
        end
        else if(stall | miss | handling_cacop) begin
            inst_req <= inst_req;
        end
        else begin
            inst_req <= 1'b1;
        end
    end
endmodule
