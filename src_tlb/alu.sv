`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/12 09:49:40
// Design Name: 
// Module Name: alu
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


module alu(
    input [31:0] src1,
    input [31:0] src2,
    input [13:0] op,

    // cpucfg signals
    output [13:0] cpucfg_addr,
    input [31:0] cpucfg_data,
    output [31:0] res
    );

    wire [31:0] add_out;
    wire [31:0] add_1;
    wire [31:0] add_2;
    wire cout;
    wire [31:0] and_out;
    wire [31:0] or_out;
    wire [31:0] nor_out;
    wire [31:0] xor_out;
    wire [31:0] slt_signed_out;
    wire [31:0] slt_unsigned_out;
    wire [31:0] sll_out;
    wire [31:0] sr_out;
    wire [31:0] lu12i_out;
    wire [31:0] un0_out;
    wire [63:0] sr64_out;


    wire add = op[0];
    wire sub = op[1];
    wire slt = op[2];
    wire sltu = op[3];
    wire and_op = op[4];
    wire or_op = op[5];
    wire nor_op = op[6];
    wire xor_op = op[7];
    wire sll = op[8];
    wire srl = op[9];
    wire sra = op[10];
    wire lui = op[11];
    wire other = op[12] | (op == 14'd0); // other operations like andn, orn, etc.
    wire cpucfg = op[13];

    // wire [32:0] src2_extended = {1'b0, src2};
    assign add_1 = src1;
    assign add_2 = (op[0]) ? src2: ~src2; // if op[0] is set, perform addition, otherwise perform subtraction
    assign {cout, add_out} = {1'b0, add_1} + {1'b0, add_2} + (op[0] ? 33'b0 : 33'b1); // add 1 for subtraction to handle two's complement
    assign slt_signed_out[0] = (src1[31] & ~src2[31]) | (~src1[31] & ~src2[31] & add_out[31]) | (src1[31] & src2[31] & add_out[31]);
    assign slt_unsigned_out[31:1] = 31'b0; // zero-extend the result
    assign slt_signed_out[31:1] = 31'b0; // zero-extend the result  
    assign slt_unsigned_out[0] = ~cout;
    assign and_out = src1 & src2;
    assign or_out = src1 | src2;
    assign nor_out = ~(src1 | src2);
    assign xor_out = src1 ^ src2;
    assign sll_out = src1 << src2[4:0];
    assign sr64_out = {{32{sra & src1[31]}}, src1} >> src2[4:0]; // sra extends sign bit, srl does not
    assign sr_out = sr64_out[31:0];
    assign lu12i_out = src2;
    assign un0_out = 32'h00000000;

    assign cpucfg_addr = src1[13:0];


    assign res = 
        ({32{add}} & add_out) |
        ({32{sub}} & add_out) |
        ({32{slt}} & slt_signed_out) |
        ({32{sltu}} & slt_unsigned_out) |
        ({32{and_op}} & and_out) |
        ({32{or_op}} & or_out) |
        ({32{nor_op}} & nor_out) |
        ({32{xor_op}} & xor_out) |
        ({32{sll}} & sll_out) |
        ({32{srl}} & sr_out) |
        ({32{sra}} & sr_out) |
        ({32{lui}} & lu12i_out) |
        ({32{cpucfg}} & cpucfg_data) | // cpucfg operation
        ({32{other}} & un0_out); // default case for other operations


endmodule

