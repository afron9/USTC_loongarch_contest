`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/01 10:47:32
// Design Name: 
// Module Name: Decoder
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
module Decoder(
    input logic llbit,
    input logic [1:0] plv,
    input logic [31:0] pc,
    input logic[62:0] inst,
    input logic tlb_excep_valid,
    //TODO: 需要tlb添加异常端口
    output logic [31:0] imm,
    output logic [21:0] op,
    output logic [`FUNC_WIDTH-1:0] func,
    output logic [31:0] predicted_nextpc,
    output logic [31:0] badv,
    output logic [`EXCEPT_WIDTH-1:0] exception
    );
    // General decode
    logic pc_fault;
    logic priv_fault;
    logic invtlb_op_eq_0;
    logic invtlb_op_eq_1;
    logic invtlb_op_eq_2;
    logic invtlb_op_eq_3;
    logic invtlb_op_eq_4;
    logic invtlb_op_eq_5;
    logic invtlb_op_eq_6;
    logic invtlb_not_exist;
    logic [30:0] pre_op;
    assign invtlb_not_exist = pre_op[13] & ~(invtlb_op_eq_0 | invtlb_op_eq_1 | invtlb_op_eq_2 | invtlb_op_eq_3 | invtlb_op_eq_4 | invtlb_op_eq_5 | invtlb_op_eq_6);
    
    logic [31:0] inst_data;
    logic pre_op_4_0_zero;
    logic pre_op_9_5_zero;
    logic pre_op_14_10_zero;
    logic pre_op_19_15_zero;
    logic pre_op_29_20_zero;
    logic pre_op_zero;
    logic [31:0] pc_plus4;
    logic [31:0] pc_b_bl;
    assign pc_fault = pc[0] | pc[1];
    assign priv_fault = plv[1] & plv[0] & op[17];
    // assign priv_fault = 1'b0;
    // TODO:添加tlb异常处理1. 有效信号；2. exception
    assign exception = pc_fault ? 7'b0010000:
                       tlb_excep_valid ? inst_data[`EXCEPT_WIDTH-1:0]:
                        op[21] | invtlb_not_exist? 7'b0011010:
                        priv_fault ? 7'b0011100:
                        7'b1111100;   
    assign predicted_nextpc = pre_op[20] | pre_op[21] ? pc_b_bl :
                              pc_plus4; 

    assign badv = {32{pc_fault | tlb_excep_valid}} & pc;
    

    // Decode alu
    logic isALUReg;
    logic isALUImm;
    logic [13:0] alu_op_reg;
    logic [13:0] alu_op_imm;
    logic [`FUNC_WIDTH-1:0] alu_func;
    logic add_reg;
    logic sub_reg;
    logic slt_reg;
    logic sltu_reg;
    logic nor_reg;
    logic and_reg;
    logic or_reg;
    logic xor_reg;
    logic sll_reg;
    logic srl_reg;
    logic sra_reg;
    logic sll_imm;
    logic srl_imm;
    logic sra_imm;
    logic slt_imm;
    logic sltu_imm;
    logic add_imm;
    logic and_imm;
    logic or_imm;
    logic xor_imm;
    logic sys_brk;
    logic sys;
    logic invalid_alu_reg;
    logic [31:0] alu_imm_sign_12;
    logic [31:0] alu_imm_unsign_12;
    logic [31:0] alu_imm_ui5;
    logic [31:0] alu_imm_20;

    // Decode Mul/Div/Priv
    logic isMULDIV;
    logic isMul;
    logic isMULW;
    logic isMULHW;
    logic isMULHWU;
    logic isPriv;
    logic isERTN;
    logic isCSRRD;
    logic isCSRWR;
    logic isCSRXCHG;
    logic isDIV_W;
    logic isMOD_W;
    logic isDIV_WU;
    logic isMOD_WU;
    logic isTLB;
    logic isTSRCH;
    logic isTRD;
    logic isTWR;
    logic isTFILL;
    logic [`FUNC_WIDTH-1:0] muldiv_func;
    logic [13:0] muldiv_op;

    logic [31:0] csr_imm_num;
    logic [31:0] invtlb_imm;

      // Decode Branch
    logic isBranch;
    logic [13:0] branch_op;
    logic [31:0] branch_imm_16;
    logic [31:0] branch_imm_26;
    logic isimm_16;
    logic isimm_26;

    
    // Decode Memory
    logic isLoad;
    logic isStore;
    logic isST_B;
    logic isST_H;
    logic isST_W;
    logic isSC_W;
    logic isLD_B;
    logic isLD_H;
    logic isLD_W;
    logic isLL_W;
    logic isLD_BU;
    logic isLD_HU;
    logic isCACOP;
    logic iscpucfg;
    logic [13:0] mem_op;
    logic [31:0] mem_sign_12;
    logic [31:0] mem_sign_14;
    logic [`FUNC_WIDTH-1:0] mem_func;

    assign inst_data = inst[62:31];
    assign pre_op = inst[30:0];
    assign pre_op_4_0_zero = ~|pre_op[4:0];
    assign pre_op_9_5_zero = ~|pre_op[9:5];
    assign pre_op_14_10_zero = ~|pre_op[14:10];
    assign pre_op_19_15_zero = ~|pre_op[19:15];
    assign pre_op_29_20_zero = ~|pre_op[30:20];
    assign pre_op_zero = pre_op_4_0_zero & pre_op_9_5_zero & pre_op_14_10_zero & pre_op_19_15_zero & pre_op_29_20_zero;
    assign sys_brk = pre_op[5] & inst_data[19] & ~inst_data[18] & inst_data[17] & ~inst_data[16] & ~inst_data[15];
    assign isALUReg = pre_op[3] & ~isMULW & ~isMULHW & ~isMULHWU;
    assign isALUImm = pre_op[5] | pre_op[6] | pre_op[7] | pre_op[8]  | pre_op[14] | pre_op[15] | pre_op[29];
    assign iscpucfg = pre_op[30];

    assign alu_op_reg = {{3'b0},sra_reg, srl_reg, sll_reg, xor_reg, nor_reg, or_reg, and_reg, sltu_reg,slt_reg, sub_reg, add_reg};
    assign alu_op_imm = {{1'b0},pre_op[29] | sys, pre_op[14], sra_imm,srl_imm,sll_imm,xor_imm,{1'b0},or_imm,and_imm,sltu_imm,slt_imm,{1'b0},add_imm | pre_op[15]};

    assign add_reg = ~inst_data[19] & ~inst_data[18] & ~inst_data[17] & ~inst_data[16] & ~inst_data[15] & pre_op[3];
    assign sub_reg = ~inst_data[19] & ~inst_data[18] & ~inst_data[17] & inst_data[16] & ~inst_data[15] & pre_op[3];
    assign slt_reg = ~inst_data[19] & ~inst_data[18] & inst_data[17] & ~inst_data[16] & ~inst_data[15] & pre_op[3];
    assign sltu_reg = ~inst_data[19] & ~inst_data[18] & inst_data[17] & ~inst_data[16] & inst_data[15] & pre_op[3];
    assign nor_reg = ~inst_data[19] & inst_data[18] & ~inst_data[17] & ~inst_data[16] & ~inst_data[15] & pre_op[3];
    assign and_reg = ~inst_data[19] & inst_data[18] & ~inst_data[17] & ~inst_data[16] & inst_data[15] & pre_op[3];
    assign or_reg = ~inst_data[19] & inst_data[18] & ~inst_data[17] & inst_data[16] & ~inst_data[15] & pre_op[3];
    assign xor_reg = ~inst_data[19] & inst_data[18] & ~inst_data[17] & inst_data[16] & inst_data[15] & pre_op[3];
    assign sll_reg = ~inst_data[19] & inst_data[18] & inst_data[17] & inst_data[16] & ~inst_data[15] & pre_op[3];
    assign srl_reg = ~inst_data[19] & inst_data[18] & inst_data[17] & inst_data[16] & inst_data[15] & pre_op[3];
    assign sra_reg = inst_data[19] & ~inst_data[18] & ~inst_data[17] & ~inst_data[16] & ~inst_data[15] & pre_op[3];
    assign invalid_alu_reg = ~(add_reg | sub_reg | slt_reg | sltu_reg | and_reg | or_reg | xor_reg | sll_reg | srl_reg | sra_reg | nor_reg) & isALUReg;

    assign sll_imm = ~inst_data[19] & ~inst_data[18] & inst_data[15] & pre_op[6];
    assign srl_imm = ~inst_data[19] & inst_data[18] & inst_data[15] & pre_op[6];
    assign sra_imm = inst_data[19] & ~inst_data[18] & inst_data[15] & pre_op[6];
    assign slt_imm =  ~inst_data[24] & ~inst_data[23] & ~inst_data[22] & pre_op[7];
    assign sltu_imm =  ~inst_data[24] & ~inst_data[23] & inst_data[22] & pre_op[7];
    assign add_imm = ~inst_data[24] & inst_data[23] & ~inst_data[22] & pre_op[7];
    assign and_imm = inst_data[24] & ~inst_data[23] & inst_data[22] & pre_op[8];
    assign or_imm = inst_data[24] & inst_data[23] & ~inst_data[22] & pre_op[8]; // Added pre_op[8] condition
    assign xor_imm = inst_data[24] & inst_data[23] & inst_data[22] & pre_op[8]; // Added pre_op[8] condition

    assign sys = pre_op[5];
    assign alu_func = {{1'b0},pre_op[15],pre_op[29],sys & ~sys_brk, sys_brk & sys};

    assign alu_imm_sign_12 = {{20{inst_data[21]}}, inst_data[21:10]};
    assign alu_imm_unsign_12 = {{20{1'b0}}, inst_data[21:10]};
    assign alu_imm_ui5 = {{27{1'b0}}, inst_data[14:10]};
    assign alu_imm_20 = {inst_data[24:5],{12'b0}};


    assign isMul = pre_op[3] & (isMULW | isMULHW | isMULHWU);   //无立即数
    assign isMULW = inst_data[19] & inst_data[18] & ~inst_data[17] & ~inst_data[16] & ~inst_data[15];   //无立即数
    assign isMULHW = inst_data[19] & inst_data[18] & ~inst_data[17] & ~inst_data[16] & inst_data[15];   //无立即数
    assign isMULHWU = inst_data[19] & inst_data[18] & ~inst_data[17] & inst_data[16] & ~inst_data[15];  //无立即数
    assign isMULDIV = isMul | pre_op[4]  | pre_op[0] | pre_op[1] | pre_op[2];//无立即数
    // csr;tlb;idle;(invtlb)
    assign isPriv = pre_op[9] | pre_op[11] | pre_op[12] | pre_op[13] | pre_op[10];
    assign isERTN = pre_op[11] & inst_data[13] & inst_data[12] & inst_data[11];//无立即数
    assign isCSRRD = pre_op[9] & ~inst_data[9] & ~inst_data[8] & ~inst_data[7] & ~inst_data[6] & ~inst_data[5];
    assign isCSRWR = pre_op[9] & ~inst_data[9] & ~inst_data[8] & ~inst_data[7] & ~inst_data[6] & inst_data[5];
    assign isCSRXCHG = pre_op[9] & ~isCSRRD & ~isCSRWR;
    assign isDIV_W = pre_op[4] & ~inst_data[19] & ~inst_data[18] & ~inst_data[17] & ~inst_data[16] & ~inst_data[15];
    assign isMOD_W = pre_op[4] & ~inst_data[19] & ~inst_data[18] & ~inst_data[17] & ~inst_data[16] & inst_data[15];
    assign isDIV_WU = pre_op[4] & ~inst_data[19] & ~inst_data[18] & ~inst_data[17] & inst_data[16] & ~inst_data[15];
    assign isMOD_WU = pre_op[4] & ~inst_data[19] & ~inst_data[18] & ~inst_data[17] & inst_data[16] & inst_data[15];
    assign isTLB =(pre_op[11] & ~isERTN)  | pre_op[13];
    assign isTSRCH = pre_op[11] & inst_data[13] & ~inst_data[12] & inst_data[11] & ~inst_data[10] ;
    assign isTRD = pre_op[11] & inst_data[13] & ~inst_data[12] & inst_data[11] & inst_data[10];
    assign isTWR = pre_op[11] & inst_data[13] & inst_data[12] & ~inst_data[11] & ~inst_data[10];
    assign isTFILL = pre_op[11] & inst_data[13] & inst_data[12] & ~inst_data[11] & inst_data[10];   
    
    // muldiv_func[4:2] :   muldiv_func[1:0] :
    // 000：tlbsrch         //01 time_tid
    // 001: tlbrd           //10 time_tvl
    // 010: tlbwr           //11 time_tvh    
    // 011: tlbfill
    // 100: ertn
    assign muldiv_func = {isTRD | isTWR | isTFILL, isTSRCH | isTWR | pre_op[13], 1'b0, pre_op[1] | pre_op[2] | pre_op[13] | isTFILL, pre_op[0] | pre_op[2] };
    assign muldiv_op = {isTLB,pre_op[0] | pre_op[1] | pre_op[2], pre_op[12],isERTN,isCSRXCHG, isCSRWR,isCSRRD,isMOD_WU, isDIV_WU,isMOD_W, isDIV_W,isMULHWU,isMULHW,isMULW};
    assign csr_imm_num = {{18'b0}, inst_data[23:10]}; 
    assign invtlb_imm = {{27'b0} ,inst_data[4:0]};

  
    assign isimm_16 = pre_op[22] | pre_op[23] | pre_op[24] | pre_op[25] | pre_op[26] | pre_op[27] | pre_op[28];
    assign isimm_26 = pre_op[20] | pre_op[21];
    assign isBranch = pre_op[20] | pre_op[21] | pre_op[22] | pre_op[23] | pre_op[24] | pre_op[25] | pre_op[26] | pre_op[27] | pre_op[28];
    assign branch_op = {{5'b0}, pre_op[28], pre_op[27], pre_op[26], pre_op[25], pre_op[24], pre_op[23], pre_op[21], pre_op[20],pre_op[22]};
    assign branch_imm_16 = {{14{inst_data[25]}}, inst_data[25:10],{2'b0}};
    assign branch_imm_26 = {{4{inst_data[9]}}, inst_data[9:0], inst_data[25:10],{2'b0}};
    

    assign mem_op = {{1'b0}, isCACOP, isLD_HU, isLD_HU | isLD_BU, isLL_W, isLL_W | isLD_W, isLL_W | isLD_W, isLL_W | isLD_W | isLD_H, isLL_W | isLD_W | isLD_H | isLD_B, isSC_W, isSC_W | isST_W, isSC_W | isST_W, isSC_W | isST_W | isST_H, isSC_W | isST_W | isST_H | isST_B};
    assign isLoad = pre_op[16] | pre_op[18];
    assign isStore = pre_op[17]  | pre_op[19] | pre_op[10];
    assign isST_B = pre_op[19] & ~inst_data[25] & inst_data[24] & ~inst_data[23] & ~inst_data[22];
    assign isST_H = pre_op[19] & ~inst_data[25] & inst_data[24] & ~inst_data[23] & inst_data[22];
    assign isST_W = pre_op[19] & ~inst_data[25] & inst_data[24] & inst_data[23] & ~inst_data[22];
    assign isSC_W = pre_op[17];
    assign isLD_B = pre_op[18] & ~inst_data[25] & ~inst_data[24] & ~inst_data[23] & ~inst_data[22];
    assign isLD_H = pre_op[18] & ~inst_data[25] & ~inst_data[24] & ~inst_data[23] & inst_data[22];
    assign isLD_W = pre_op[18] & ~inst_data[25] & ~inst_data[24] & inst_data[23] & ~inst_data[22];
    assign isLL_W = pre_op[16] ;
    assign isLD_BU = pre_op[18] & inst_data[25] & ~inst_data[24] & ~inst_data[23] & ~inst_data[22];
    assign isLD_HU = pre_op[18] & inst_data[25] & ~inst_data[24] & ~inst_data[23] & inst_data[22];
    assign isCACOP = pre_op[10];
    assign mem_sign_12 = {{20{inst_data[21]}}, inst_data[21:10]};
    assign mem_sign_14 = {{16{inst_data[23]}}, inst_data[23:10], {2'b0}}; 
    assign mem_func = inst_data[4:0] & {5{isCACOP}} | {4'b0,llbit} & {5{isSC_W}}; 

    // General decode
    assign op[14] = isALUReg & ~invalid_alu_reg;
    assign op[15] = isALUImm | iscpucfg;
    assign op[16] = isMULDIV;
    assign op[17] = isPriv;
    assign op[18] = isBranch;
    assign op[19] = isLoad;
    assign op[20] = isStore;
    assign op[21] = invalid_alu_reg | pre_op_zero;

    assign op[13:0] =   isALUReg ? alu_op_reg :
                        isALUImm ? alu_op_imm :
                        iscpucfg ? `cpucfg_op :
                        isLoad | isStore ? mem_op[13:0] :
                        (isMULDIV|isPriv) ? muldiv_op :
                        isBranch ? branch_op : 14'b0;
    
    assign func =   isALUImm ? alu_func :
                    pre_op[10] ? mem_func :
                    (isMULDIV|isPriv) ? muldiv_func : 5'b0;

    assign imm = (isALUImm & pre_op[6]) ? alu_imm_ui5 :
                 isALUImm & pre_op[7] ?  alu_imm_sign_12 :
                 isALUImm & pre_op[8] ? alu_imm_unsign_12 :
                 isALUImm & (pre_op[14] | pre_op[15]) ? alu_imm_20 :
                 isPriv & pre_op[9]? csr_imm_num :
                 pre_op[13] ? invtlb_imm :
                 isimm_16 ? branch_imm_16 :
                 isimm_26 ? branch_imm_26 :
                 isSC_W | isLL_W ? mem_sign_14 :
                 isLoad | isStore ? mem_sign_12 : 32'b0;

    assign invtlb_op_eq_0 = (inst_data[4:0] == 32'h0);
    assign invtlb_op_eq_1 = (inst_data[4:0] == 32'h1);
    assign invtlb_op_eq_2 = (inst_data[4:0] == 32'h2);
    assign invtlb_op_eq_3 = (inst_data[4:0] == 32'h3);
    assign invtlb_op_eq_4 = (inst_data[4:0] == 32'h4);
    assign invtlb_op_eq_5 = (inst_data[4:0] == 32'h5);
    assign invtlb_op_eq_6 = (inst_data[4:0] == 32'h6);
    

     BLevelPAdder  BLevelPAdder_inst_0 (
      .io_src1(pc),
      .io_src2(32'h4),
      .io_cin(1'h0),
      .io_res(pc_plus4),
      .io_cout(/* unused */)
    );

    BLevelPAdder  BLevelPAdder_inst_1 (
      .io_src1(pc),
      .io_src2(branch_imm_26),
      .io_cin(1'h0),
      .io_res(pc_b_bl),
      .io_cout(/* unused */)
    );
    
endmodule
