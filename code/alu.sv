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
    input [31:0] imm,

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
    // wire cpucfg = op[13];
    wire cpucfg = 1'b0;

    wire rriwinz = op[13];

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

    wire [4:0] rj_base = imm[4:0];
    wire [4:0] offset = imm[9:5];
    wire [4:0] rk_base = imm[14:10];
    // wire [4:0] rj_base_offset = ({1'b0, rj_base}+{1'b0, offset})
    wire [5:0] rj_tail;
    wire [5:0] rj_top;

    wire [5:0] rk_tail;
    wire [5:0] rk_top;
    assign rj_tail = rj_base;
    assign rj_top = ((rj_base + offset)>6'd32) ? 6'd32:  (rj_base + offset);

    assign rk_tail = rk_base;
    assign rk_top = ((rk_base + offset)>6'd32) ? 6'd32:  (rk_base + offset);
    // assign 


    wire [31:0] rj_SIgn0; //= {src1[31:rj_base+offset], src1[rj_base+offset-1:rj_base], src1[rj_base-1: 0]};
    // assign rj_SIgn0 = src1[rj_base+offset-1:rj_base]<<rj_base;
    // wire [31:0] temp = rj_base+offset-1;
    assign rj_SIgn0 = (src1<< (6'd32 - rj_top))>>(6'd32 - rj_top + rj_tail);
    wire [5:0] rj_num = rj_SIgn0[0]+rj_SIgn0[1]+rj_SIgn0[2]+rj_SIgn0[3]+rj_SIgn0[4]+rj_SIgn0[5]+rj_SIgn0[6]+rj_SIgn0[7]+
                        rj_SIgn0[8]+rj_SIgn0[9]+rj_SIgn0[10]+rj_SIgn0[11]+rj_SIgn0[12]+rj_SIgn0[13]+rj_SIgn0[14]+
                        rj_SIgn0[15]+rj_SIgn0[16]+rj_SIgn0[17]+rj_SIgn0[18]+rj_SIgn0[19]+rj_SIgn0[20]+rj_SIgn0[21]+
                        rj_SIgn0[22]+rj_SIgn0[23]+rj_SIgn0[24]+rj_SIgn0[25]+rj_SIgn0[26]+rj_SIgn0[27]+rj_SIgn0[28]+
                        rj_SIgn0[29]+rj_SIgn0[30]+rj_SIgn0[31];
    // wire [31:0] rd_temp = 
    // wire mask = ((32'hffff_ffff <<(6'd32 - rk_top))>>(6'd32 - rk_top + rk_tail))<<rk_tail;
    // wire [31:0] rd_result = {src2[31:rd_base+offset], src2[rd_base+rj_num-1:rd_base],src2[rd_base+offset-1: rd_base+rj_num] ,src2[rd_base-1: 0]};
    wire [31:0] mask_0 = (32'hffff_ffff << (6'd32 - rk_tail))>>(6'd32 - rk_tail);
    wire [31:0] mask_1 = ((32'hffff_ffff << (6'd32 - rk_tail - rj_num_))>>(6'd32 - rk_tail - rj_num_ + rk_tail)) << (rk_tail);
    wire [31:0] mask_2 = ((32'hffff_ffff << (6'd32 - rk_top))>>(6'd32 - rk_top + rk_base + rj_num_)) << (rk_base + rj_num_);
    wire [31:0] mask_3 = (32'hffff_ffff >> (rk_top))<<(rk_top);

    wire [31:0] mask_T = mask_1 | mask_2;
    // wire [31:0] mask_temp = 
     
    wire [5:0] rd_offset = rk_top - rk_tail;
    wire [31:0] rd_width;
    assign rd_width = rk_top - rk_tail;
    // wire [31:0] rj_num_ = (rj_num % rd_width);
    wire [31:0] rj_num_ = (rj_num);
    // wire [31:0] temp_0 = (mask_1 & src2)<<(rd_offset - rj_num_);
    // wire [31:0] temp_1 = (mask_2 & src2) >>(rj_num_);
    wire [31:0] temp_0 = (mask_1 & src2);
    wire [31:0] temp_1 = (mask_2 & src2);
    wire [31:0] temp_T = temp_0 | temp_1;
    wire [63:0] temp_F = {temp_T, temp_T}>>rj_num;

    

    wire [31:0] temp_shift = temp_F[31:0] & mask_T;
    
    
    // wire [31:0] rd_result = (rj_num > rd_width)? (mask_0 & src2) | (mask_3  &src2) : (mask_0 & src2) | temp_0 | temp_1 | (mask_3  &src2);
    wire [31:0] rd_result = ((rk_base + offset) > 6'd32) ?(mask_0 & src2) | temp_shift | (mask_3 &src2) : (mask_0 & src2) | (temp_0<<(rd_offset - rj_num_)) | (temp_1>>(rj_num_)) | (mask_3 &src2);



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
        ({32{rriwinz}} & rd_result) |
        ({32{other}} & un0_out); // default case for other operations


endmodule

