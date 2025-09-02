`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/02 10:51:05
// Design Name: 
// Module Name: csr_reg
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


module csr_reg(
    input clk,
    input rst,
    input [13:0] rd_addr,
    input [13:0] wr_addr,
    input [31:0] wr_data,
    input csr_wr_en,
    output [31:0] rd_data,

    input [13:0] cpucfg_addr0,
    output [31:0] cpucfg_data0,
    input [13:0] cpucfg_addr1,
    output [31:0] cpucfg_data1,
    input [13:0] cpucfg_addr2,
    output [31:0] cpucfg_data2,

    input [31:0] tlbidx_in,
    input tlbrd_en,

    output [31:0] eentry_out,//发生例外后跳转的地址
    output [31:0] era_out,//异常返回地址，ertn后给出
    output [63:0] timer_64_out,
    output [31:0] tid_out,
    output llbit_out,
    // output [27:0] lladdr_out,
    // output [31:0] ctag_out,
    output [9:0] asid_out,
    output [18:0] vppn_out,
    // output [31:0] tlbehi_out,
    output [31:0] tlbelo0_out,
    output [31:0] tlbelo1_out,
    output [31:0] tlbidx_out,

    output [ 4:0] rand_index,
    //output disable_cache_out,

    output [31:0] dmw0_out,
    output [31:0] dmw1_out,
    output [31:0] tlbrentry_out,
    output [1:0] plv_out,
    output [5:0] ecode_out,

    output [1:0] datf_out,
    output [1:0] datm_out,
    output pg_out,
    output da_out,

    input excp_flush,
    input excp_tlbrefill,
    input ertn,

    //与excp_flush一同给出，例外
    input [5:0] ecode_in,
    input [8:0] esubcode_in,
    input [31:0] era_in,


    input badv_error_in,
    input [31:0]badv_addr_in,
    input llbit_set_in,
    input tlbsrch_in,
    input tlbsrch_found,
    input [3:0]tlbsrch_index,

    input [31:0]tlbehi_in,
    input [18:0]excp_tlb_vppn,
    input excp_tlb,
    input [31:0]tlbelo0_in,
    input [31:0]tlbelo1_in,
    input [9:0]asid_in,
    input interrupt_en,
    input [7:0] interrupt,

    output logic asid_change,

    // output is_privileged,

    output has_int

    `ifdef DIFFTEST_EN
    ,
    output [31:0] rand_index_diff,
    output [31:0] csr_crmd_diff_0,
    output [31:0] csr_prmd_diff_0,
    output [31:0] csr_ecfg_diff_0,
    output [31:0] csr_estat_diff_0,
    output [31:0] csr_era_diff_0,
    output [31:0] csr_badv_diff_0,
    output [31:0] csr_eentry_diff_0,
    output [31:0] csr_tlbidx_diff_0,
    output [31:0] csr_tlbehi_diff_0,
    output [31:0] csr_tlbelo0_diff_0,
    output [31:0] csr_tlbelo1_diff_0,
    output [31:0] csr_asid_diff_0,
    output [31:0] csr_pgdl_diff_0,
    output [31:0] csr_pgdh_diff_0,
    output [31:0] csr_save0_diff_0,
    output [31:0] csr_save1_diff_0,
    output [31:0] csr_save2_diff_0,
    output [31:0] csr_save3_diff_0,
    output [31:0] csr_tid_diff_0,
    output [31:0] csr_tcfg_diff_0,
    output [31:0] csr_tval_diff_0,
    output [31:0] csr_ticlr_diff_0,
    output [31:0] csr_llbctl_diff_0,
    output [31:0] csr_tlbrentry_diff_0,
    output [31:0] csr_dmw0_diff_0,
    output [31:0] csr_dmw1_diff_0
    `endif
    );
    localparam  CRMD = 14'h00,
                PRMD = 14'h01,
                EUEN = 14'h02,
                ECFG = 14'h04,
                ESTAT = 14'h05,
                ERA = 14'h06,
                BADV = 14'h07,
                EENTRY = 14'h0c,
                TLBIDX = 14'h10,
                TLBEHI = 14'h11,
                TLBELO0 = 14'h12,
                TLBELO1 = 14'h13,
                ASID = 14'h18,
                PGDL = 14'h19,
                PGDH = 14'h1a,
                PGD = 14'h1b,
                CPUID = 14'h20,
                SAVE0 = 14'h30,
                SAVE1 = 14'h31,
                SAVE2 = 14'h32,
                SAVE3 = 14'h33,
                TID = 14'h40,
                TCFG = 14'h41,
                TVAL = 14'h42,
                TICLR = 14'h44,
                LLBCTL = 14'h60,
                TLBRENTRY = 14'h88,
                CTAG = 14'h98,//
                DMW0 = 14'h180,
                DMW1 = 14'h181;
localparam CNTC = 14'h43;
localparam BRK = 14'h100;//
localparam DISABLE_CACHE = 14'h101;//
localparam CPUCFG_1  = 14'h01;//
localparam CPUCFG_2  = 14'h02;//
localparam CPUCFG_10 = 14'h10;//
localparam CPUCFG_11 = 14'h11;//
localparam CPUCFG_12 = 14'h12;//
localparam CPUCFG_13 = 14'h13;//

reg [31:0] csr_crmd;
reg [31:0] csr_prmd;
// reg [31:0] csr_euen;
reg [31:0] csr_ecfg;
reg [31:0] csr_estat;
reg [31:0] csr_era;
reg [31:0] csr_badv;
reg [31:0] csr_eentry;
reg [31:0] csr_tlbidx;
reg [31:0] csr_tlbehi;
reg [31:0] csr_tlbelo0;
reg [31:0] csr_tlbelo1;
reg [31:0] csr_asid;
reg [31:0] csr_pgdl;
reg [31:0] csr_pgdh;
// reg [31:0] csr_pgd;
reg [31:0] csr_cpuid;
reg [31:0] csr_save0;
reg [31:0] csr_save1;
reg [31:0] csr_save2;
reg [31:0] csr_save3;
reg [31:0] csr_tid;
reg [31:0] csr_tcfg;
reg [31:0] csr_tval;
reg [31:0] csr_ticlr;
reg [31:0] csr_llbctl;
reg [31:0] csr_tlbrentry;
// reg [31:0] csr_ctag;
reg [31:0] csr_dmw0;
reg [31:0] csr_dmw1;

// reg [31:0] csr_brk;
// reg [31:0] csr_disable_cache;
reg [31:0] csr_cpucfg1;
reg [31:0] csr_cpucfg2;
reg [31:0] csr_cpucfg10;
reg [31:0] csr_cpucfg11;
reg [31:0] csr_cpucfg12;
reg [31:0] csr_cpucfg13;
reg [31:0] csr_cntc;//

wire crmd_wen   = csr_wr_en & (wr_addr == CRMD);
wire prmd_wen   = csr_wr_en & (wr_addr == PRMD);
wire euen_wen   = csr_wr_en & (wr_addr == EUEN);
wire ecfg_wen   = csr_wr_en & (wr_addr == ECFG);
wire estat_wen  = csr_wr_en & (wr_addr == ESTAT);
wire era_wen    = csr_wr_en & (wr_addr == ERA);
wire badv_wen   = csr_wr_en & (wr_addr == BADV);
wire eentry_wen = csr_wr_en & (wr_addr == EENTRY);
wire tlbidx_wen = csr_wr_en & (wr_addr == TLBIDX);
wire tlbehi_wen = csr_wr_en & (wr_addr == TLBEHI);
wire tlbelo0_wen = csr_wr_en & (wr_addr == TLBELO0);
wire tlbelo1_wen = csr_wr_en & (wr_addr == TLBELO1);
wire asid_wen   = csr_wr_en & (wr_addr == ASID);
wire pgdl_wen   = csr_wr_en & (wr_addr == PGDL);
wire pgdh_wen   = csr_wr_en & (wr_addr == PGDH);
wire pgd_wen    = csr_wr_en & (wr_addr == PGD);
wire cpuid_wen  = csr_wr_en & (wr_addr == CPUID);
wire save0_wen  = csr_wr_en & (wr_addr == SAVE0);
wire save1_wen  = csr_wr_en & (wr_addr == SAVE1);
wire save2_wen  = csr_wr_en & (wr_addr == SAVE2);
wire save3_wen  = csr_wr_en & (wr_addr == SAVE3);
wire tid_wen    = csr_wr_en & (wr_addr == TID);
wire tcfg_wen   = csr_wr_en & (wr_addr == TCFG);
wire tval_wen   = csr_wr_en & (wr_addr == TVAL);
wire ticlr_wen  = csr_wr_en & (wr_addr == TICLR);
wire llbctl_wen = csr_wr_en & (wr_addr == LLBCTL);
wire tlbrentry_wen = csr_wr_en & (wr_addr == TLBRENTRY);
wire ctag_wen   = csr_wr_en & (wr_addr == CTAG);
wire dmw0_wen   = csr_wr_en & (wr_addr == DMW0);
wire dmw1_wen   = csr_wr_en & (wr_addr == DMW1);
wire brk_wen    = csr_wr_en & (wr_addr == BRK);
wire cntc_wen   = csr_wr_en & (wr_addr == CNTC);    


wire [31:0] csr_pgd;
assign csr_pgd = csr_badv[31]?csr_pgdh : csr_pgdl;

wire eret_excp_tlbrefill; 
assign eret_excp_tlbrefill = csr_estat[`ECODE] == 6'h3f;

wire tlbrd_valid_wr_en;
wire tlbrd_invalid_wr_en;
assign tlbrd_valid_wr_en = tlbrd_en && (~tlbidx_in[`NE]);
assign tlbrd_invalid_wr_en = tlbrd_en &&  tlbidx_in[`NE];
assign no_forward   = !excp_tlbrefill && !(eret_excp_tlbrefill && ertn) && !crmd_wen;

assign pg_out = (eret_excp_tlbrefill & ertn)|
                crmd_wen & wr_data[`PG]|
                no_forward & csr_crmd[`PG];

// assign pg_out = crmd_wen & wr_data[`PG]| csr_crmd[`PG];


// assign da_out = crmd_wen & wr_data[`DA]|csr_crmd[`DA];

assign da_out       = excp_tlbrefill & 1'b1                      |
                      (eret_excp_tlbrefill && ertn) & 1'b0 |
                      crmd_wen       & wr_data[`DA]              |
                      no_forward     & csr_crmd[`DA];

         

assign has_int = ((csr_ecfg[`LIE] & csr_estat[`IS]) != 13'b0) & csr_crmd[`IE]; //发生中断

reg [63:0]timer_64;
reg        llbit;
// reg [27:0] lladdr;
assign eentry_out   = csr_eentry;
assign era_out      = csr_era;
assign timer_64_out = timer_64 + {{32{csr_cntc[31]}}, csr_cntc}; //计时器补偿
assign tid_out      = csr_tid;
assign llbit_out    = llbit;
// assign lladdr_out   = lladdr;

assign vppn_out     = (csr_wr_en && wr_addr == TLBEHI) ? wr_data[`VPPN] : csr_tlbehi[`VPPN];
// assign tlbehi_out   = csr_tlbehi;
assign tlbelo0_out  = csr_tlbelo0;
assign tlbelo1_out  = csr_tlbelo1;
assign tlbidx_out   = csr_tlbidx;
assign rand_index   = timer_64[4:0];
//assign disable_cache_out = csr_disable_cache[0];

assign dmw0_out     = dmw0_wen ? wr_data : csr_dmw0;
assign dmw1_out     = dmw1_wen ? wr_data : csr_dmw1;

assign tlbrentry_out = csr_tlbrentry;
assign ecode_out = csr_estat[`ECODE];

assign datf_out     = csr_crmd[`DATF];
assign datm_out     = csr_crmd[`DATM];

assign plv_out = {2{excp_flush}} & 2'b0            |
                      {2{ertn}} & csr_prmd[`PPLV] |
                      {2{crmd_wen  }} & wr_data[`PLV]   |
                      {2{!excp_flush && !ertn && !crmd_wen}} & csr_crmd[`PLV];

// assign is_privileged = (csr_crmd[`PLV] == 2'b0); //特权级

assign rd_data = {32{rd_addr == CRMD  }}  & csr_crmd    |
                 {32{rd_addr == PRMD  }}  & csr_prmd    |
                 {32{rd_addr == ECFG  }}  & csr_ecfg    |
                 {32{rd_addr == ESTAT }}  & csr_estat   |
                 {32{rd_addr == ERA   }}  & csr_era	    |
                 {32{rd_addr == BADV  }}  & csr_badv    |
                 {32{rd_addr == EENTRY}}  & csr_eentry  |
                 {32{rd_addr == TLBIDX}}  & csr_tlbidx  |
                 {32{rd_addr == TLBEHI}}  & csr_tlbehi  |
                 {32{rd_addr == TLBELO0}} & csr_tlbelo0 |
                 {32{rd_addr == TLBELO1}} & csr_tlbelo1 |
                 {32{rd_addr == ASID  }}  & csr_asid    |
                 {32{rd_addr == PGDL  }}  & csr_pgdl    |
                 {32{rd_addr == PGDH  }}  & csr_pgdh    |
                 {32{rd_addr == PGD   }}  & csr_pgd     |
                 {32{rd_addr == CPUID }}  & csr_cpuid   |
                 {32{rd_addr == SAVE0 }}  & csr_save0   |
                 {32{rd_addr == SAVE1 }}  & csr_save1   |
                 {32{rd_addr == SAVE2 }}  & csr_save2   |
                 {32{rd_addr == SAVE3 }}  & csr_save3   |
                 {32{rd_addr == TID   }}  & csr_tid     |
                 {32{rd_addr == TCFG  }}  & csr_tcfg    |
                 {32{rd_addr == CNTC  }}  & csr_cntc    |
                 {32{rd_addr == TICLR }}  & csr_ticlr   |
                 {32{rd_addr == LLBCTL}}  & {csr_llbctl[31:1], llbit} |
                 {32{rd_addr == TVAL  }}  & csr_tval    |
                 {32{rd_addr == TLBRENTRY}} & csr_tlbrentry   |
                 {32{rd_addr == DMW0}}    & csr_dmw0    |
                 {32{rd_addr == DMW1}}    & csr_dmw1;

assign cpucfg_data0 = {32{cpucfg_addr0 == CPUCFG_1 }}  & csr_cpucfg1    |
                     {32{cpucfg_addr0 == CPUCFG_2 }}  & csr_cpucfg2    |
                     {32{cpucfg_addr0 == CPUCFG_10 }} & csr_cpucfg10   |
                     {32{cpucfg_addr0 == CPUCFG_11 }} & csr_cpucfg11   |
                     {32{cpucfg_addr0 == CPUCFG_12 }} & csr_cpucfg12   |
                     {32{cpucfg_addr0 == CPUCFG_13 }} & csr_cpucfg13   ;

assign cpucfg_data1 = {32{cpucfg_addr1 == CPUCFG_1 }}  & csr_cpucfg1    |
                     {32{cpucfg_addr1 == CPUCFG_2 }}  & csr_cpucfg2    |
                     {32{cpucfg_addr1 == CPUCFG_10 }} & csr_cpucfg10   |
                     {32{cpucfg_addr1 == CPUCFG_11 }} & csr_cpucfg11   |
                     {32{cpucfg_addr1 == CPUCFG_12 }} & csr_cpucfg12   |
                     {32{cpucfg_addr1 == CPUCFG_13 }} & csr_cpucfg13   ;
assign cpucfg_data2 = {32{cpucfg_addr2 == CPUCFG_1 }}  & csr_cpucfg1    |
                     {32{cpucfg_addr2 == CPUCFG_2 }}  & csr_cpucfg2    |
                     {32{cpucfg_addr2 == CPUCFG_10 }} & csr_cpucfg10   |
                     {32{cpucfg_addr2 == CPUCFG_11 }} & csr_cpucfg11   |
                     {32{cpucfg_addr2 == CPUCFG_12 }} & csr_cpucfg12   |
                     {32{cpucfg_addr2 == CPUCFG_13 }} & csr_cpucfg13   ;

//CRMD
always @(posedge clk or posedge rst) begin
    if (rst) begin
        csr_crmd[ `PLV] <=  2'b0;
        csr_crmd[  `IE] <=  1'b0;
        csr_crmd[  `DA] <=  1'b1;
        csr_crmd[  `PG] <=  1'b0;
        csr_crmd[`DATF] <=  2'b0;
        csr_crmd[`DATM] <=  2'b0;
        csr_crmd[31: 9] <= 23'b0;
    end
    else if (excp_flush) begin
        csr_crmd[ `PLV] <=  2'b0;
        csr_crmd[  `IE] <=  1'b0;
        if (excp_tlbrefill) begin
            csr_crmd [`DA] <= 1'b1;
            csr_crmd [`PG] <= 1'b0;
        end
    end
    else if (ertn) begin
        csr_crmd[ `PLV] <= csr_prmd[`PPLV];
        csr_crmd[  `IE] <= csr_prmd[`PIE ];
        if (csr_estat[`ECODE] == 6'h3f) begin
            csr_crmd[`DA] <= 1'b0;
            csr_crmd[`PG] <= 1'b1;
        end 
    end 
    else if (crmd_wen) begin
        csr_crmd[ `PLV] <= wr_data[ `PLV];
        csr_crmd[  `IE] <= wr_data[	 `IE];
        csr_crmd[  `DA] <= wr_data[	 `DA];
        csr_crmd[  `PG] <= wr_data[  `PG];
        csr_crmd[`DATF] <= wr_data[`DATF];
        csr_crmd[`DATM] <= wr_data[`DATM];
    end
end

//PRMD
always @(posedge clk) begin
    if (rst) begin
        csr_prmd[`PPLV] <=  2'b0;
        csr_prmd[`PIE] <=  1'b0;
        csr_prmd[31: 3] <= 29'b0;
    end
    else if (excp_flush) begin
        csr_prmd[`PPLV] <= csr_crmd[`PLV];
        csr_prmd[`PIE] <= csr_crmd[`IE];
    end 
    else if (prmd_wen) begin
        csr_prmd[`PPLV] <= wr_data[`PPLV];
        csr_prmd[`PIE] <= wr_data[ `PIE];
    end
end

//EUEN

//ECFG
always @(posedge clk) begin
    if (rst) begin
        csr_ecfg <= 32'b0;
    end
    else if (ecfg_wen) begin
        csr_ecfg[`LIE1] <= wr_data[`LIE1];
        csr_ecfg[`LIE2] <= wr_data[`LIE2];
    end
end

reg timer_en;

//ESTAT
always @(posedge clk) begin
    if (rst) begin
        csr_estat <= 32'b0;
        timer_en <= 1'b0;
    end
    else if(ticlr_wen && wr_data[`TICLR_CLR]) begin
        csr_estat[11] <= 1'b0;
    end//清除定时中断
    else if(tcfg_wen) begin
        timer_en <= wr_data[`EN];
    end
    else if(timer_en &(csr_tval == 32'b0)) begin
        csr_estat[11] <= 1'b1; //定时中断
        timer_en <= csr_tcfg[`PERIODIC];
    end
    else if(interrupt_en)begin
        csr_estat[9:2] <= interrupt;
    end
    
    if (excp_flush) begin
        csr_estat[   `ECODE] <= ecode_in;
        csr_estat[`ESUBCODE] <= esubcode_in;
    end
    else if (estat_wen) begin
        csr_estat[1:0] <= wr_data[1:0];
    end
end

//TCFG
always @(posedge clk) begin
    if (rst) begin
        csr_tcfg[`EN] <= 1'b0;
    end
    else if (tcfg_wen) begin
        csr_tcfg[`EN] <= wr_data[`EN];
        csr_tcfg[`PERIODIC] <= wr_data[`PERIODIC];
        csr_tcfg[`INITVAL] <= wr_data[`INITVAL];
    end
end

//ERA
always @(posedge clk) begin

    if (rst) begin
        csr_era <= 32'b0;
    end
    else if (excp_flush) begin
        csr_era <= era_in;
    end
    else if (era_wen) begin
        csr_era <= wr_data;
    end
end

//BADV
always @(posedge clk ) begin
    if(rst)begin
        csr_badv <= 32'b0;
    end
    else if(badv_wen)begin
        csr_badv <= wr_data;
    end
    else if(badv_error_in)begin
        csr_badv <= badv_addr_in;
    end
end

//EENTRY
always @(posedge clk) begin
    if (rst) begin
        csr_eentry[31:0] <= 32'b0;
    end
    else if (eentry_wen) begin
        csr_eentry[31:6] <= wr_data[31:6];
    end
end

//CPUCID
always @(posedge clk) begin
    if (rst) begin
        csr_cpuid <= 32'b0;
    end 
end

//SAVE0
always @(posedge clk) begin
    if (save0_wen) begin
        csr_save0 <= wr_data;
    end 
end

//SAVE1
always @(posedge clk) begin
    if (rst) begin
        csr_save1 <= 32'b0;
    end 
    else if (save1_wen) begin
        csr_save1 <= wr_data;
    end 
end

//SAVE2
always @(posedge clk) begin
    if (save2_wen) begin
        csr_save2 <= wr_data;
    end 
end

//SAVE3
always @(posedge clk) begin
    if (save3_wen) begin
        csr_save3 <= wr_data;
    end 
end

//LLBCTL
always @(posedge clk ) begin
    if(rst)begin
        csr_llbctl <= 32'b0;
        llbit <= 1'b0;
    end
    else if(ertn)begin
        if(csr_llbctl[`KLO])begin
            csr_llbctl[`KLO] <= 1'b0;
        end
        else begin
            llbit <= 1'b0;
        end
    end
    else if(llbctl_wen)begin
        csr_llbctl[`KLO] <= wr_data[`KLO];
        if(wr_data[`WCLLB]) begin
            llbit <= 1'b0;
        end
    end
    else if(llbit_set_in) begin
        llbit <= 1'b1;
    end
end

//TLBIDX
always @(posedge clk) begin
    if (rst) begin
        csr_tlbidx[23: 4] <= 20'b0;
        csr_tlbidx[30]    <= 1'b0;
		csr_tlbidx[`INDEX]<= 4'b0;
    end
    else if (tlbidx_wen) begin
		csr_tlbidx[`INDEX] <= wr_data[`INDEX];
        csr_tlbidx[`PS_CSR]    <= wr_data[`PS_CSR];
        csr_tlbidx[`NE]    <= wr_data[`NE];
    end
    else if (tlbsrch_in) begin
        if (tlbsrch_found) begin
            csr_tlbidx[`INDEX] <= tlbsrch_index;
            csr_tlbidx[`NE]    <= 1'b0;
        end
        else begin
            csr_tlbidx[`NE] <= 1'b1;
        end
    end
    else if (tlbrd_valid_wr_en) begin
        csr_tlbidx[`PS_CSR] <= tlbidx_in[`PS_CSR];
        csr_tlbidx[`NE] <= 1'b0;
    end
    else if (tlbrd_invalid_wr_en) begin
        csr_tlbidx[`PS_CSR] <= 6'b0;
        csr_tlbidx[`NE] <= 1'b1;
    end
end

//TLBEHI
always @(posedge clk ) begin
    if(rst) begin
        csr_tlbehi <= 32'b0;
    end
    else if(tlbehi_wen)begin
        csr_tlbehi[`VPPN] <= wr_data[`VPPN];
    end
    else if(tlbrd_valid_wr_en)begin
        csr_tlbehi[`VPPN] <= tlbehi_in[`VPPN];
    end
    else if (tlbrd_invalid_wr_en) begin
        csr_tlbehi[`VPPN] <= 19'b0;
    end
    else if (excp_tlb) begin
        csr_tlbehi[`VPPN] <= excp_tlb_vppn;
    end
end

//tlbelo0
always @(posedge clk) begin
    if (rst) begin
        csr_tlbelo0[7] <= 1'b0;
    end
    else if (tlbelo0_wen) begin
        csr_tlbelo0[`TLB_V]   <= wr_data[`TLB_V];
        csr_tlbelo0[`TLB_D]   <= wr_data[`TLB_D];
        csr_tlbelo0[`TLB_PLV] <= wr_data[`TLB_PLV];
        csr_tlbelo0[`TLB_MAT] <= wr_data[`TLB_MAT];
        csr_tlbelo0[`TLB_G]   <= wr_data[`TLB_G];
        csr_tlbelo0[`TLB_PPN] <= wr_data[`TLB_PPN];
    end
    else if (tlbrd_valid_wr_en) begin
        csr_tlbelo0[`TLB_V]   <= tlbelo0_in[`TLB_V];
        csr_tlbelo0[`TLB_D]   <= tlbelo0_in[`TLB_D];
        csr_tlbelo0[`TLB_PLV] <= tlbelo0_in[`TLB_PLV];
        csr_tlbelo0[`TLB_MAT] <= tlbelo0_in[`TLB_MAT];
        csr_tlbelo0[`TLB_G]   <= tlbelo0_in[`TLB_G];
        csr_tlbelo0[`TLB_PPN] <= tlbelo0_in[`TLB_PPN];
    end
    else if (tlbrd_invalid_wr_en) begin
        csr_tlbelo0[`TLB_V]   <= 1'b0;
        csr_tlbelo0[`TLB_D]   <= 1'b0;
        csr_tlbelo0[`TLB_PLV] <= 2'b0;
        csr_tlbelo0[`TLB_MAT] <= 2'b0;
        csr_tlbelo0[`TLB_G]   <= 1'b0;
        csr_tlbelo0[`TLB_PPN] <= 24'b0;
    end
end

//tlbelo1
always @(posedge clk) begin
    if (rst) begin
        csr_tlbelo1[7] <= 1'b0;
    end
    else if (tlbelo1_wen) begin
        csr_tlbelo1[`TLB_V]   <= wr_data[`TLB_V];
        csr_tlbelo1[`TLB_D]   <= wr_data[`TLB_D];
        csr_tlbelo1[`TLB_PLV] <= wr_data[`TLB_PLV];
        csr_tlbelo1[`TLB_MAT] <= wr_data[`TLB_MAT];
        csr_tlbelo1[`TLB_G]   <= wr_data[`TLB_G];
        csr_tlbelo1[`TLB_PPN] <= wr_data[`TLB_PPN];
    end
    else if (tlbrd_valid_wr_en) begin
        csr_tlbelo1[`TLB_V]   <= tlbelo1_in[`TLB_V];
        csr_tlbelo1[`TLB_D]   <= tlbelo1_in[`TLB_D];
        csr_tlbelo1[`TLB_PLV] <= tlbelo1_in[`TLB_PLV];
        csr_tlbelo1[`TLB_MAT] <= tlbelo1_in[`TLB_MAT];
        csr_tlbelo1[`TLB_G]   <= tlbelo1_in[`TLB_G];
        csr_tlbelo1[`TLB_PPN] <= tlbelo1_in[`TLB_PPN];
    end
    else if (tlbrd_invalid_wr_en) begin
        csr_tlbelo1[`TLB_V]   <= 1'b0;
        csr_tlbelo1[`TLB_D]   <= 1'b0;
        csr_tlbelo1[`TLB_PLV] <= 2'b0;
        csr_tlbelo1[`TLB_MAT] <= 2'b0;
        csr_tlbelo1[`TLB_G]   <= 1'b0;
        csr_tlbelo1[`TLB_PPN] <= 24'b0;
    end
end

//ASID
always @(posedge clk) begin
    if (rst) begin
        csr_asid[31:10] <= 22'h280; //ASIDBITS = 10
        csr_asid[`TLB_ASID] <= 10'b0;
    end
    else if (asid_wen) begin
        csr_asid[`TLB_ASID] <= wr_data[`TLB_ASID];
    end
    else if (tlbrd_valid_wr_en) begin
        csr_asid[`TLB_ASID] <= asid_in;
    end
    else if (tlbrd_invalid_wr_en) begin
        csr_asid[`TLB_ASID] <= 10'b0;
    end
end
assign asid_out     = asid_wen?wr_data[`TLB_ASID]:
                        tlbrd_valid_wr_en?asid_in:
                        tlbrd_invalid_wr_en?10'b0:csr_asid[`TLB_ASID];

//PGDL
always @(posedge clk) begin
    if (rst) begin
        csr_pgdl <= 32'b0;
    end
    else if (pgdl_wen) begin
        csr_pgdl[`BASE] <= wr_data[`BASE];
    end 
end

//PGDH
always @(posedge clk) begin
    if (rst) begin
        csr_pgdh <= 32'b0;
    end
    else if (pgdh_wen) begin
        csr_pgdh[`BASE] <= wr_data[`BASE];
    end
end

//PGD

//TLBRENTRY
always @(posedge clk) begin
    if (rst) begin
        csr_tlbrentry[5:0] <= 6'b0;
    end
    else if (tlbrentry_wen) begin
        csr_tlbrentry[`TLBRENTRY_PA] <= wr_data[`TLBRENTRY_PA];
    end
end

//DMW0
always @(posedge clk) begin
    if (rst) begin
        csr_dmw0 <= 32'b0;
    end
    else if (dmw0_wen) begin
        csr_dmw0[`PLV0] <= wr_data[`PLV0];
        csr_dmw0[`PLV3] <= wr_data[`PLV3];
        csr_dmw0[`DMW_MAT] <= wr_data[`DMW_MAT];
        csr_dmw0[`PSEG] <= wr_data[`PSEG];
        csr_dmw0[`VSEG] <= wr_data[`VSEG];
    end
end
//DMW1
always @(posedge clk) begin
    if (rst) begin
        csr_dmw1 <= 32'b0;
    end
    else if (dmw1_wen) begin
        csr_dmw1[`PLV0] <= wr_data[`PLV0];
        csr_dmw1[`PLV3] <= wr_data[`PLV3];
        csr_dmw1[`DMW_MAT] <= wr_data[`DMW_MAT];
        csr_dmw1[`PSEG] <= wr_data[`PSEG];
        csr_dmw1[`VSEG] <= wr_data[`VSEG];
    end 
end

//TID
always @(posedge clk) begin
    if (rst) begin
        csr_tid <= 32'b0;
    end
    else if (tid_wen) begin
        csr_tid <= wr_data;
    end
end

//TVAL
always @(posedge clk) begin
    if (rst) begin
        csr_tval <= 32'b0;
    end
    else if (tcfg_wen) begin
        csr_tval <= {wr_data[`INITVAL], 2'b0};
    end
    else if (timer_en) begin
        if (csr_tval == 32'b0) begin
            csr_tval <= csr_tcfg[`PERIODIC] ? {csr_tcfg[`INITVAL], 2'b0} : 32'hffffffff;
        end
        else begin
            csr_tval <= csr_tval - 1'b1;
        end
    end
end

//TICLR
always @(posedge clk) begin
    if (rst) begin
        csr_ticlr <= 32'b0;
    end
end

//TIMER_64
always @(posedge clk) begin
    if (rst) begin
        timer_64 <= 64'b0;
    end
    else begin
        timer_64 <= timer_64 + 1'b1;
    end
end

//cntc
always @(posedge clk) begin
    if (rst) begin
        csr_cntc <= 32'b0;
    end
    else if (cntc_wen) begin
        csr_cntc <= wr_data;
    end
end

//cpucfg1
always @(posedge clk) begin
    if (rst) begin
        csr_cpucfg1 <= 32'h1f1f4;
    end
end

//cpucfg2
always @(posedge clk) begin
    if (rst) begin
        csr_cpucfg2 <= 32'h0;
    end
end

//cpucfg10
always @(posedge clk) begin
    if (rst) begin
        csr_cpucfg10 <= 32'h0000_0005;
    end
end

//cpucfg11
always @(posedge clk) begin
    if (rst) begin
        csr_cpucfg11 <= 32'h06060003;
    end
end

//cpucfg12
always @(posedge clk) begin
    if (rst) begin
        csr_cpucfg12 <= 32'h08040001;
    end
end

//cpucfg13
always @(posedge clk) begin
    if (rst) begin
        csr_cpucfg13 <= 32'h0000_0000;
    end
end

// always @(posedge clk) begin
//     asid_change <= asid_wen | tlbrd_valid_wr_en | tlbrd_invalid_wr_en;
// end

assign asid_change = asid_wen | tlbrd_valid_wr_en | tlbrd_invalid_wr_en;

`ifdef DIFFTEST_EN
assign csr_crmd_diff_0 = csr_crmd;
assign csr_prmd_diff_0 = csr_prmd;
assign csr_ecfg_diff_0 = csr_ecfg;
assign csr_estat_diff_0 = csr_estat;
assign csr_era_diff_0 = csr_era;
assign csr_badv_diff_0 = csr_badv;
assign csr_eentry_diff_0 = csr_eentry;
assign csr_tlbidx_diff_0 = csr_tlbidx;
assign csr_tlbehi_diff_0 = csr_tlbehi;
assign csr_tlbelo0_diff_0 = csr_tlbelo0;
assign csr_tlbelo1_diff_0 = csr_tlbelo1;
assign csr_asid_diff_0 = csr_asid;
assign csr_pgdl_diff_0 = csr_pgdl;
assign csr_pgdh_diff_0 = csr_pgdh;
assign csr_save0_diff_0 = csr_save0;
assign csr_save1_diff_0 = csr_save1;
assign csr_save2_diff_0 = csr_save2;
assign csr_save3_diff_0 = csr_save3;
assign csr_tid_diff_0 = csr_tid;
assign csr_tcfg_diff_0 = csr_tcfg;
assign csr_tval_diff_0 = csr_tval;
assign csr_ticlr_diff_0 = csr_ticlr;
assign csr_llbctl_diff_0 = csr_llbctl;
assign csr_tlbrentry_diff_0 = csr_tlbrentry;
assign csr_dmw0_diff_0 = csr_dmw0;
assign csr_dmw1_diff_0 = csr_dmw1;
assign rand_index_diff = {27'b0, rand_index};
`endif

endmodule
