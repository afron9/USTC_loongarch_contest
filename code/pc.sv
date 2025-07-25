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
    input wire [31:0] npc,
    input wire stall,
    input wire flush,
    input wire miss,
    output reg [31:0] pc,
    output reg inst_req
    );

    always @(posedge clk) begin
        if(reset) begin
            pc <= initial_addr;
        end
        else if(flush) begin
            pc <= 32'h00000000;
        end
        else if(stall | miss ) begin
            pc <= pc;
        end
        else begin
            pc <= npc;
        end
    end

    
    always @(posedge clk) begin
        if(flush) begin
            inst_req <= 1'b0;
        end
        else if(stall | miss) begin
            inst_req <= inst_req;
        end
        else begin
            inst_req <= 1'b1;
        end
    end
endmodule
