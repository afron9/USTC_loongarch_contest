`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/12 21:09:37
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
    input [31:0]src1,   //jirl
    input [31:0]src2,
    input [31:0]imm,
    input [31:0]pc,
    input [13:0]op,
    output  [31:0]nextpc,
    output  [31:0]wdata,

    ////分支预测使用
    input [31:0] predPc,
    output  JumpEn,
    output  predFail
    );


    wire [31:0] addr2;
    wire [32:0] addr_out;

    logic jirl, b, bl, beq, bne, blt, bge, bltu, bgeu, blt_JumpEn;

    assign addr2 = ~src2;
    assign addr_out = src1 + addr2 + 1; // 计算 src1 - src2
    assign jirl = op[0];
    assign b = op[1];
    assign bl = op[2];
    assign beq = op[3];
    assign bne = op[4];
    assign blt = op[5];
    assign bge = op[6];
    assign bltu = op[7];
    assign bgeu = op[8];
    assign blt_JumpEn = (src1[31] & (~src2[31]))|(~(src1[31] ^ src2[31]) & addr_out[31]);


    assign JumpEn = jirl | b | bl |
                    (beq & (src1 == src2)) |
                    (bne & (src1 != src2)) |
                    (blt & blt_JumpEn) |
                    (bge & (~blt_JumpEn)) |
                    (bltu & (~addr_out[32])) |
                    (bgeu & (addr_out[32]));

    wire [31:0] pc_addr;


    assign pc_addr = jirl ? src1 : pc; // 
    assign nextpc = JumpEn ? (pc_addr + imm) : (pc + 32'h4); 
    assign wdata = pc + 32'h4;
    // assign predFail = (predPc != (nextpc - pc)); // 分支预测失败
    assign predFail = predPc != nextpc; // 分支预测失败
endmodule
