`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/04 20:08:32
// Design Name: 
// Module Name: br_top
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


module br_top(
    input clk,
    input rst,
    input [31:0]src1,//jirl
    input [31:0]src2,
    input [31:0]imm,
    input [31:0]pc,
    input [13:0]op,
    output reg [31:0]nextpc,
    output reg [31:0]wdata,

    input valid,
    output reg valid_out,
    output reg wdata_valid,

    ////分支预测使用
    input [31:0]predPc,
    output reg JumpEn,
    output reg predFail
    );

    wire [31:0] addr;
    wire [31:0] addr2;
    wire addr_out;
    assign addr2 = ~src2 + 1;
    assign {addr_out, addr} = src1 + addr2; // 计算 src1 - src2
    assign jirl = op[0];
    assign b = op[1];
    assign bl = op[2];
    assign beq = op[3];
    assign bne = op[4];
    assign blt = op[5];
    assign bge = op[6];
    assign bltu = op[7];
    assign bgeu = op[8];
    assign blt_JumpEn = (src1[31]&(~src2[31]))|(~(src1[31]^src2[31])&addr[31]);


    wire JumpEn_T;
    assign JumpEn_T = jirl | b | bl |
                    (beq & (src1 == src2)) |
                    (bne & (src1 != src2)) |
                    (blt & blt_JumpEn) |
                    (bge & (~blt_JumpEn)) |
                    (bltu & (~addr_out)) |
                    (bgeu & (addr_out));

    wire [31:0] pc_addr;
    wire [31:0] nextpc_T;
    wire [31:0] wdata_T;
    wire predFail_T;
    assign pc_addr = jirl ? src1 : pc; // 
    assign nextpc_T = JumpEn_T ? (pc_addr + imm) : (pc + 32'h4); 
    assign wdata_T = pc + 32'h4;
    assign predFail_T = (predPc != nextpc_T); // 分支预测失败
    always @(posedge clk ) begin
        if(rst) begin
            nextpc <= 32'b0;
            wdata <= 32'b0;
            valid_out <= 1'b0;
            wdata_valid <= 1'b0;
            JumpEn <= 1'b0;
            predFail <= 1'b0;
        end else begin
            nextpc <= nextpc_T;
            wdata <= wdata_T;
            valid_out <= valid;
            wdata_valid <= jirl | bl;
            JumpEn <= JumpEn_T;
            predFail <= predFail_T;

        end
    end
    
endmodule
