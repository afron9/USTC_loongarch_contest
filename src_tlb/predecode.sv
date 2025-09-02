`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/05/26 16:55:59
// Design Name: 
// Module Name: predecode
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

`include "defs.vh"

module predecode(
    // pc related
    input wire [31:0] pc,
    input wire [31:0] inst,
    input wire tlb_excep_valid,
    input wire r_cache_valid,
    // TODO: 添加tlb异常端口
    // Fetch Queue related
    output wire [`Fetch_Queue_Width-1:0] msg,
    output wire is_b,
    output wire [31:0]  pre_dest,
    output wire inst_valid

    ,
    
    output pd_gs_isBr,
    output pd_gs_jumpEn,
    output [1:0] pd_gs_jumpType,
    input [31:0]btb_jumpTgt
    
    );

// optimization

    logic [5:0] op_31_26;
    logic [3:0] op_25_22;
    logic [1:0] op_25_24;
    logic [1:0] op_21_20;
    logic [4:0] op_19_15;
    logic [4:0] op_14_10;
    logic [4:0] op_9_5;
    logic [4:0] op_4_0;

    logic [63:0] op_31_26_d;
    logic [15:0] op_25_22_d;
    logic [3:0] op_25_24_d;
    logic [3:0] op_21_20_d;
    logic [31:0] op_19_15_d;
    logic [31:0] op_14_10_d;
    logic [31:0] op_9_5_d;
    logic [31:0] op_4_0_d;

    logic [30:0] op_pre;
    logic time_tid;
    logic time_tvl;
    logic time_tvh;
    logic alu_reg;
    logic div;
    logic sys;
    logic shift_ui5;
    logic alu_si12;
    logic alu_ui12;
    logic csr;
    logic cacop;
    logic tlb;
    logic idle;
    logic invtlb;
    logic lu12i;
    logic pcadd;
    logic ll;
    logic sc;
    logic ld;
    logic st;
    logic b;
    logic bl;
    logic jirl;
    logic beq;
    logic bne;
    logic blt;
    logic bge;
    logic bltu;
    logic bgeu;
    logic ibar;
    logic dbar;
    logic preld;
    logic csrrd;
    logic csrwr;
    logic csrxchg;
    logic add_maybe;
    logic sub_maybe;
    logic slt_maybe;
    logic sltu_maybe;
    logic nor_maybe;
    logic and_maybe;
    logic or_maybe;
    logic xor_maybe;
    logic sll_maybe;
    logic srl_maybe;
    logic sra_maybe;
    logic mul_maybe;
    logic mulh_maybe;
    logic mulhsu_maybe;
    logic isn_alu_mul;
    logic cpucfg;

    logic [4:0] rd;
    logic [4:0] rj;
    logic [4:0] rk;
    logic br;
    logic rdVld;
    logic rjVld;
    logic rkVld;

    assign op_31_26 = inst[31:26];
    assign op_25_22 = inst[25:22];
    assign op_25_24 = inst[25:24];
    assign op_21_20 = inst[21:20];
    assign op_19_15 = inst[19:15];
    assign op_14_10 = inst[14:10];
    assign op_9_5 = inst[9:5];
    assign op_4_0 = inst[4:0];
    

   
    decoder_2_4  decoder_2_4_inst (
      .in(op_21_20),
      .out(op_21_20_d)
    );

    decoder_2_4  decoder_2_4_inst_a (
      .in(op_25_24),
      .out(op_25_24_d)
    );

  decoder_4_16  decoder_4_16_inst (
    .in(op_25_22),
    .out(op_25_22_d)
  );


  decoder_5_32  decoder_5_32_inst (
    .in(op_19_15),
    .out(op_19_15_d)
  );

  decoder_5_32  decoder_5_32_inst_a (
    .in(op_14_10),
    .out(op_14_10_d)
  );

  decoder_5_32  decoder_5_32_inst_b (
    .in(op_9_5),
    .out(op_9_5_d)
  );

  decoder_5_32  decoder_5_32_inst_c (
    .in(op_4_0),
    .out(op_4_0_d)
  );

  decoder_6_64  decoder_6_64_inst (
    .in(op_31_26),
    .out(op_31_26_d)
  );





// predecode
  assign cpucfg = op_31_26_d[0] & op_25_22_d[0] & op_21_20_d[0] & op_19_15_d[0] & op_14_10_d[27]; // 一定是cpucfg指令
  assign add_maybe = op_19_15_d[0];
  assign sub_maybe = op_19_15_d[2];
  assign slt_maybe = op_19_15_d[4];
  assign sltu_maybe = op_19_15_d[5];
  assign nor_maybe = op_19_15_d[8];
  assign and_maybe = op_19_15_d[9];
  assign or_maybe = op_19_15_d[10];
  assign xor_maybe = op_19_15_d[11];
  assign sll_maybe = op_19_15_d[14];
  assign srl_maybe = op_19_15_d[15];
  assign sra_maybe = op_19_15_d[16];
  assign mul_maybe = op_19_15_d[24];
  assign mulh_maybe = op_19_15_d[25];
  assign mulhsu_maybe = op_19_15_d[26];
  assign isn_alu_mul = ~(add_maybe | sub_maybe | slt_maybe | sltu_maybe | nor_maybe | and_maybe | or_maybe | xor_maybe | sll_maybe | srl_maybe | sra_maybe | mul_maybe | mulh_maybe | mulhsu_maybe) & alu_reg; // 乘法指令 

  assign time_tid = op_31_26_d[0] & op_25_22_d[0] & op_21_20_d[0] & op_19_15_d[0] & op_14_10_d[24] & op_4_0_d[0];   //满足一下条件，指令一定是RDCNTID.W没有另一种可能
  assign time_tvl = op_31_26_d[0] & op_25_22_d[0] & op_21_20_d[0] & op_19_15_d[0] & op_14_10_d[24]  & op_9_5_d[0];  //满足以下条件，指令一定是RDCNTVL.W没有另一种可能
  assign time_tvh = op_31_26_d[0] & op_25_22_d[0] & op_21_20_d[0] & op_19_15_d[0] & op_14_10_d[25] & op_9_5_d[0];   //满足以下条件，指令一定是RDCNTVH.W没有另一种可能
  assign alu_reg = op_31_26_d[0] & op_25_22_d[0] & op_21_20_d[1];   //可能是ALU指令，乘法指令和无效指令,还需要15-19
  assign div = op_31_26_d[0] & op_25_22_d[0] & op_21_20_d[2] & ~sys;  //可能是除法指令，也可能是无效指令,还需要15-19
  assign sys = op_31_26_d[0] & op_25_22_d[0] & op_21_20_d[2] & (op_19_15_d[20] | op_19_15_d[22]); //只能是sys指令
  assign alu_si12 = op_31_26_d[0] & (op_25_22_d[8] | op_25_22_d[9] | op_25_22_d[10]) ; //只能是si12指令

  assign shift_ui5 = op_31_26_d[0] & op_25_22_d[1] & op_21_20_d[0] & ( op_19_15_d[1] | op_19_15_d[9] | op_19_15_d[17] );   //满足以下条件，指令一定是SLLI.W、SRLI.W、SRAI.W，没有其他可能

  assign alu_ui12 = op_31_26_d[0] & (op_25_22_d[13] | op_25_22_d[14] | op_25_22_d[15]); //只能是ui12指令
  assign csr = op_31_26_d[1] & op_25_24_d[0];   //一定是csr指令
  assign csrrd = csr & op_9_5_d[0];
  assign csrwr = csr & op_9_5_d[1];
  assign csrxchg = csr & ~(csrrd | csrwr); // 一定是csrxchg指令
  assign cacop = op_31_26_d[1] & op_25_22_d[8]; // 一定是cacop指令
  assign tlb = op_31_26_d[1] & op_25_22_d[9] & op_21_20_d[0] & op_19_15_d[16] & (op_14_10_d[10] | op_14_10_d[11] | op_14_10_d[12] | op_14_10_d[13] | op_14_10_d[14]) & op_9_5_d[0] & op_4_0_d[0];   //一定是tlb或者ertn指令
  assign idle = op_31_26_d[1] & op_25_22_d[9] & op_21_20_d[0] & op_19_15_d[17]; // 一定是idle指令
  assign invtlb = op_31_26_d[1] & op_25_22_d[9] & op_21_20_d[0] & op_19_15_d[19]; // 一定是invtlb指令
  assign lu12i = op_31_26_d[5] & ~inst[25];  // 一定是lu12i指令
  assign pcadd = op_31_26_d[7] & ~inst[25]; // 一定是pcadd指令
  assign ll = op_31_26_d[8] & op_25_24_d[0];  // 一定是ll指令
  assign sc = op_31_26_d[8] & op_25_24_d[1];  // 一定是sc指令
  assign st = op_31_26_d[10] & (op_25_22_d[4] | op_25_22_d[5] | op_25_22_d[6]);  // 一定是st指令
  assign ld = op_31_26_d[10] & (op_25_22_d[0] | op_25_22_d[1] | op_25_22_d[2] | op_25_22_d[8] | op_25_22_d[9]);  // 一定是ld指令
  assign jirl = op_31_26_d[19] ; // 一定是jirl指令
  assign b = op_31_26_d[20] ; // 一定是b指令
  assign bl = op_31_26_d[21] ; // 一定是bl指令
  assign beq = op_31_26_d[22] ; // 一定是beq指令
  assign bne = op_31_26_d[23] ; // 一定是bne指令
  assign blt = op_31_26_d[24] ; // 一定是blt指令
  assign bge = op_31_26_d[25] ; // 一定是bge指令
  assign bltu = op_31_26_d[26] ; // 一定是bltu指令
  assign bgeu = op_31_26_d[27] ; // 一定是bgeu指令
  assign ibar = op_31_26_d[14] & op_25_22_d[1] & op_21_20_d[3] & op_19_15_d[5]; // 一定是ibar指令
  assign dbar = op_31_26_d[14] & op_25_22_d[1] & op_21_20_d[3] & op_19_15_d[4]; // 一定是dbar指令
  assign preld = op_31_26_d[10] & op_25_22_d[11]; // 一定是preld指令
  assign br = beq | bne | blt | bge | bltu | bgeu;

  



assign op_pre[0] = time_tid;
assign op_pre[1] = time_tvl;
assign op_pre[2] = time_tvh;
assign op_pre[3] = alu_reg;
assign op_pre[4] = div;
assign op_pre[5] = sys;
assign op_pre[6] = shift_ui5;
assign op_pre[7] = alu_si12;
assign op_pre[8] = alu_ui12;
assign op_pre[9] = csr;
assign op_pre[10] = cacop;
// assign op_pre[10] = 1'b0;
assign op_pre[11] = tlb;
assign op_pre[12] = idle; 
assign op_pre[13] = invtlb;
assign op_pre[14] = lu12i;
assign op_pre[15] = pcadd;  
assign op_pre[16] = ll;
assign op_pre[17] = sc;
assign op_pre[18] = ld;
assign op_pre[19] = st;
assign op_pre[20] = b;
assign op_pre[21] = bl;
assign op_pre[22] = jirl;
assign op_pre[23] = beq;
assign op_pre[24] = bne;  
assign op_pre[25] = blt;
assign op_pre[26] = bge;
assign op_pre[27] = bltu;
assign op_pre[28] = bgeu;
assign op_pre[29] = ibar | dbar | preld;
// assign op_pre[29] = ibar | dbar | preld | cacop;
assign op_pre[30] = cpucfg; // cpucfg指令

// 纠正指令
assign is_b = (b | bl | (jirl&(rj == 5'b1) & (rd == 5'b0))) & (pre_dest != btb_jumpTgt);



assign rdVld = ~(sys | cacop | tlb | idle | invtlb | st | b | br | ibar | dbar | preld | isn_alu_mul) & (|rd);
assign rd = (time_tid) ? inst[9:5] :
            (bl) ? 5'b00001 :
            inst[4:0]; // 默认值

assign rjVld = ~(time_tid | time_tvl | time_tvh | sys | csrrd | csrwr | tlb | idle | lu12i | pcadd | ibar | dbar | preld | b | bl);
assign rj = inst[9:5];

assign rkVld = alu_reg | div | invtlb | sc | st | br | csrxchg | csrwr;
assign rk = (sc | st | br | csrwr | csrxchg) ? inst[4:0] :
            inst[14:10];

assign inst_valid = r_cache_valid;
logic [31:0] jumpTgt;
assign jumpTgt = is_b? pre_dest : btb_jumpTgt;


assign msg = {tlb_excep_valid, pd_gs_jumpType, jumpTgt, pc, inst, op_pre, rj, rk, rd, rjVld, rkVld, rdVld};    //TODO:添加tlb异常端口

BLevelPAdder  BLevelPAdder_inst_0 (
  .io_src1(pc),
  .io_src2({{4{inst[9]}}, inst[9:0],inst[25:10], 2'b00}),
  .io_cin(1'h0),
  .io_res(pre_dest),
  .io_cout(/* unused */)
);

assign pd_gs_isBr = (b | bl | beq | bne | blt | bge | bltu | bgeu | jirl)&inst_valid;
assign pd_gs_jumpEn = (b | bl | jirl)&inst_valid;
assign pd_gs_jumpType = ({2{bl}}&2'b10 |
                        {2{jirl&(rj == 5'b1) & (rd == 5'b0)}}&2'b11|
                        {2{b| beq | bne | blt | bge | bltu | bgeu}}&2'b01)&({2{inst_valid}});


endmodule
