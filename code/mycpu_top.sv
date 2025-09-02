`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/17 20:49:59
// Design Name: 
// Module Name: CPU_test_top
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

module core_top(
  input logic aclk,
  input logic aresetn,
  input logic [7:0] intrpt,

  output logic [3:0] arid,
  output logic [31:0] araddr,
  output logic [7:0] arlen,
  output logic [2:0] arsize,
  output logic [1:0] arburst,
  output logic [1:0] arlock,
  output logic [3:0] arcache,
  output logic [2:0] arprot,
  output logic arvalid,
  input logic arready,

  input logic [3:0] rid,
  input logic [31:0] rdata,
  input logic [1:0] rresp,
  input logic rlast,
  input logic rvalid,
  output logic rready,
  output logic [3:0] awid,
  output logic [31:0] awaddr,
  output logic [7:0] awlen,
  output logic [2:0] awsize,
  output logic [1:0] awburst,
  output logic [1:0] awlock,
  output logic [3:0] awcache,
  output logic [2:0] awprot,
  output logic awvalid,
  input logic awready,
  output logic [3:0] wid,
  output logic [31:0] wdata,
  output logic [3:0] wstrb,
  output logic wlast,
  output logic wvalid,
  input logic wready,
  input logic [3:0] bid,
  input logic [1:0] bresp,
  input logic bvalid,
  output logic bready,

      //debug
    input           break_point,//无需实现功能，仅提供接口即可，输入1’b0
    input           infor_flag,//无需实现功能，仅提供接口即可，输入1’b0
    input  [ 4:0]   reg_num,//无需实现功能，仅提供接口即可，输入5’b0
    output          ws_valid,//无需实现功能，仅提供接口即可
    output [31:0]   rf_rdata,//无需实现功能，仅提供接口即可
  output logic [31:0] debug0_wb_pc,
  output logic [4:0] debug0_wb_rf_wnum,
  output logic [31:0] debug0_wb_rf_wdata,
  output logic [3:0] debug0_wb_rf_wen

  `ifdef DIFFTEST_EN
  ,
    output logic [31:0] pregs[0:67]

  `endif


    );
    logic clock;
    logic reset;
    logic full;
    logic deq_valid;
    logic [21:0] deq_op;
    logic [`FUNC_WIDTH-1:0] deq_func;
    logic debug_valid0;
    logic debug_valid1;
    logic [21:0] debug_wb_op0;
    logic [21:0] debug_wb_op1;
    logic [`FUNC_WIDTH-1:0] debug_wb_func0;
    logic [`FUNC_WIDTH-1:0] debug_wb_func1;
    logic [31:0] debug_wb_pc0;
    logic [31:0] debug_wb_pc1;
    logic [4:0] debug_wb_rf_wnum0;
    logic [4:0] debug_wb_rf_wnum1;
    logic [31:0] debug_wb_rf_wdata0;
    logic [31:0] debug_wb_rf_wdata1;
    logic debug_wb_rf_wen0;
    logic debug_wb_rf_wen1;

    assign clock = aclk;
    assign reset = ~aresetn;
    assign debug0_wb_rf_wen = {4{debug_wb_rf_we_&deq_valid}}; 

    logic ld_en_0;
    logic ld_en_1;
    logic [31:0] ld_vaddr_0;
    logic [31:0] ld_vaddr_1;
    logic [31:0] ld_paddr_0;
    logic [31:0] ld_paddr_1;

    CPU  CPU_inst (
      .clock(clock),
      .reset(reset),
      .intrpt(intrpt),

      .arid(arid),
      .araddr(araddr),
      .arlen(arlen),
      .arsize(arsize),
      .arburst(arburst),
      .arlock(arlock),
      .arcache(arcache),
      .arprot(arprot),
      .arvalid(arvalid),
      .arready(arready),
      .rid(rid),
      .rdata(rdata),
      .rresp(rresp),
      .rlast(rlast),
      .rvalid(rvalid),
      .rready(rready),
      .awid(awid),
      .awaddr(awaddr),
      .awlen(awlen),
      .awsize(awsize),
      .awburst(awburst),
      .awlock(awlock),
      .awcache(awcache),
      .awprot(awprot),
      .awvalid(awvalid),
      .awready(awready),
      .wid(wid),
      .wdata(wdata),
      .wstrb(wstrb),
      .wlast(wlast),
      .wvalid(wvalid),
      .wready(wready),
      .bid(bid),
      .bresp(bresp),
      .bvalid(bvalid),
      .bready(bready),

      .debug0_wb_pc(debug_wb_pc0),
      .debug1_wb_pc(debug_wb_pc1),
      .debug0_wb_rf_wnum(debug_wb_rf_wnum0),
      .debug1_wb_rf_wnum(debug_wb_rf_wnum1),
      .debug0_wb_rf_wdata(debug_wb_rf_wdata0),
      .debug1_wb_rf_wdata(debug_wb_rf_wdata1),
      .debug0_wb_rf_wen(debug_wb_rf_wen0),
      .debug1_wb_rf_wen(debug_wb_rf_wen1),
      .debug0_valid(debug_valid0),
      .debug1_valid(debug_valid1),
      .debug0_wb_op(debug_wb_op0),
      .debug1_wb_op(debug_wb_op1),
      .debug0_wb_func(debug_wb_func0),
      .debug1_wb_func(debug_wb_func1),
      
    .debug0_wb_inst(debug_wb_inst0),
    .debug1_wb_inst(debug_wb_inst1)



      `ifdef DIFFTEST_EN
      ,
    .inst_valid_diff(inst_valid_diff),
    .cnt_inst_diff(cnt_inst_diff),
    .timer_64_diff(timer_64_diff),
    .inst_ld_en_diff(inst_ld_en_diff),
    .ld_paddr_diff(ld_paddr_diff),
    .ld_vaddr_diff(ld_vaddr_diff),
    .inst_st_en_diff(inst_st_en_diff),
    .st_paddr_diff(st_paddr_diff),
    .st_vaddr_diff(st_vaddr_diff),
    .st_data_diff(st_data_diff),
    .csr_rstat_en_diff(csr_rstat_en_diff),
    .csr_data_diff(csr_data_diff),
    .excp_flush_diff(excp_flush_diff),
    .ertn_flush_diff(ertn_flush_diff),
    .tlbfill_en_diff(tlbfill_en_diff),
    .ws_csr_ecode_diff(ws_csr_ecode_diff),
    .rand_index_diff(rand_index_diff),
    .csr_crmd_diff_0(csr_crmd_diff_0),
    .csr_prmd_diff_0(csr_prmd_diff_0),
    .csr_ecfg_diff_0(csr_ecfg_diff_0),
    .csr_estat_diff_0(csr_estat_diff_0),
    .csr_era_diff_0(csr_era_diff_0),
    .csr_badv_diff_0(csr_badv_diff_0),
    .csr_eentry_diff_0(csr_eentry_diff_0),
    .csr_tlbidx_diff_0(csr_tlbidx_diff_0),
    .csr_tlbehi_diff_0(csr_tlbehi_diff_0),
    .csr_tlbelo0_diff_0(csr_tlbelo0_diff_0),
    .csr_tlbelo1_diff_0(csr_tlbelo1_diff_0),
    .csr_asid_diff_0(csr_asid_diff_0),
    .csr_pgdl_diff_0(csr_pgdl_diff_0),
    .csr_pgdh_diff_0(csr_pgdh_diff_0),
    .csr_save0_diff_0(csr_save0_diff_0),
    .csr_save1_diff_0(csr_save1_diff_0),
    .csr_save2_diff_0(csr_save2_diff_0),
    .csr_save3_diff_0(csr_save3_diff_0),
    .csr_tid_diff_0(csr_tid_diff_0),
    .csr_tcfg_diff_0(csr_tcfg_diff_0),
    .csr_tval_diff_0(csr_tval_diff_0),
    .csr_ticlr_diff_0(csr_ticlr_diff_0),
    .csr_llbctl_diff_0(csr_llbctl_diff_0),
    .csr_tlbrentry_diff_0(csr_tlbrentry_diff_0),
    .csr_dmw0_diff_0(csr_dmw0_diff_0),
    .csr_dmw1_diff_0(csr_dmw1_diff_0),
    .reg_logic(reg_logic),
    .pregs(pregs),
    .time_jumpEn(time_jumpEn),
    .csr_rstat(csr_rstat),
    .excp_valid(excp_valid),
    .exceptionPC(exceptionPC),
    .exceptioninst(exceptioninst),
    .ld_en_0(ld_en_0),
    .ld_en_1(ld_en_1),
    .ld_vaddr_0(ld_vaddr_0),
    .ld_vaddr_1(ld_vaddr_1),
    .ld_paddr_0(ld_paddr_0),
    .ld_paddr_1(ld_paddr_1)
    `endif
    );


  commit2_to_1  commit2_to_1_inst (
    .clk(clock),
    .rst(reset),
    .enq_0_valid(debug_valid0),
    .enq_1_valid(debug_valid1),
    .enq_0_rd(debug_wb_rf_wnum0),
    .enq_1_rd(debug_wb_rf_wnum1),
    .enq_0_wdata(debug_wb_rf_wdata0),
    .enq_1_wdata(debug_wb_rf_wdata1),
    .enq_0_pc(debug_wb_pc0),
    .enq_1_pc(debug_wb_pc1),
    .enq_0_inst(debug_wb_inst0),
    .enq_1_inst(debug_wb_inst1),
    .enq_0_wen(debug_wb_rf_wen0),
    .enq_1_wen(debug_wb_rf_wen1),

    .enq_0_op(debug_wb_op0),
    .enq_1_op(debug_wb_op1),
    .enq_0_func(debug_wb_func0),
    .enq_1_func(debug_wb_func1),
    .full(full),
    .deq_ready(1'b1),
    .deq_valid(deq_valid),
    .deq_rd(debug0_wb_rf_wnum),
    .deq_wdata(debug0_wb_rf_wdata),
    .deq_pc(debug0_wb_pc),
    .deq_op(deq_op),
    .deq_func(deq_func),
    .deq_inst(debug_wb_inst),
    .deq_wen(debug_wb_rf_we_)


  );

wire debug_wb_rf_we_;
wire [31:0] debug_wb_inst0;
wire [31:0] debug_wb_inst1;
wire [31:0] debug_wb_inst;
   `ifdef DIFFTEST_EN
  wire inst_valid_diff;
  wire cnt_inst_diff;
  wire [63:0]timer_64_diff;
  wire inst_ld_en_diff;
  wire [31:0]ld_paddr_diff;
  wire [31:0]ld_vaddr_diff;
  wire inst_st_en_diff;
  wire [31:0]st_paddr_diff;
  wire [31:0]st_vaddr_diff;
  wire [31:0]st_data_diff;
  wire csr_rstat_en_diff;
  wire [31:0]csr_data_diff; 
  wire excp_flush_diff;
  wire ertn_flush_diff;
  wire tlbfill_en_diff;
  wire [31:0]ws_csr_ecode_diff;
  wire [31:0]rand_index_diff;
  wire [6:0]reg_logic[0:31];

  reg [31:0]regs_r[0:31];

always @(posedge aclk) begin
    if (reset) begin
        {cmt0_valid, cmt_cnt_inst, cmt_timer_64, cmt_inst_ld_en_0, cmt_ld_paddr_0, cmt_ld_vaddr_0, cmt_inst_st_en, cmt_st_paddr, cmt_st_vaddr, cmt_st_data, cmt_csr_rstat_en, cmt_csr_data} <= 0;
        {cmt0_wen, cmt0_wdest, cmt0_wdata, cmt0_pc, cmt0_inst, cmt1_valid, cmt1_wen, cmt1_wdest, cmt1_wdata, cmt1_pc, cmt1_inst} <= 0;
        {trap, trap_code, cycleCnt, instrCnt} <= 0;
        {cmt_inst_ld_en_1, cmt_ld_paddr_1, cmt_ld_vaddr_1} <= 0;
        {exceptionPC_reg, exceptioninst_reg} <= 0;
        regs_r[0] <= 0;
        regs_r[1] <= 0;
        regs_r[2] <= 0;
        regs_r[3] <= 0;
        regs_r[4] <= 0;
        regs_r[5] <= 0;
        regs_r[6] <= 0;
        regs_r[7] <= 0;
        regs_r[8] <= 0;
        regs_r[9] <= 0;
        regs_r[10] <= 0;
        regs_r[11] <= 0;
        regs_r[12] <= 0;
        regs_r[13] <= 0;
        regs_r[14] <= 0;
        regs_r[15] <= 0;
        regs_r[16] <= 0;
        regs_r[17] <= 0;
        regs_r[18] <= 0;
        regs_r[19] <= 0;
        regs_r[20] <= 0;
        regs_r[21] <= 0;
        regs_r[22] <= 0;
        regs_r[23] <= 0;
        regs_r[24] <= 0;
        regs_r[25] <= 0;
        regs_r[26] <= 0;
        regs_r[27] <= 0;
        regs_r[28] <= 0;
        regs_r[29] <= 0;
        regs_r[30] <= 0;
        regs_r[31] <= 0;
    end else if (~trap) begin
        cmt0_valid       <= debug_valid0          ;
        cmt_cnt_inst    <= time_jumpEn              ;
        cmt_timer_64    <= timer_64_diff            ;
        cmt_inst_ld_en_0  <= ld_en_0          ;
        cmt_ld_paddr_0    <= ld_paddr_0            ;
        cmt_ld_vaddr_0    <= ld_vaddr_0            ;
        cmt_inst_ld_en_1  <= ld_en_1          ;
        cmt_ld_paddr_1    <= ld_paddr_1            ;
        cmt_ld_vaddr_1    <= ld_vaddr_1            ;
        cmt_inst_st_en  <= inst_st_en_diff          ;
        cmt_st_paddr    <= st_paddr_diff            ;
        cmt_st_vaddr    <= st_vaddr_diff            ;
        cmt_st_data     <= st_data_diff             ;
        cmt_csr_rstat_en<= csr_rstat_en_diff        ;
        cmt_csr_data    <= csr_data_diff            ;

        cmt0_wen     <=  debug_wb_rf_wen0            ;
        cmt0_wdest   <=  {3'd0, debug_wb_rf_wnum0}   ;
        cmt0_wdata   <=  debug_wb_rf_wdata0          ;
        cmt0_pc      <=  debug_wb_pc0                ;
        cmt0_inst    <=  debug_wb_inst0              ;

        cmt1_valid   <=  debug_valid1                ;
        cmt1_wen     <=  debug_wb_rf_wen1            ;
        cmt1_wdest   <=  {3'd0, debug_wb_rf_wnum1}   ;
        cmt1_wdata   <=  debug_wb_rf_wdata1          ;
        cmt1_pc      <=  debug_wb_pc1                ;
        cmt1_inst    <=  debug_wb_inst1              ;

        exceptionPC_reg <= exceptionPC;
        exceptioninst_reg <= exceptioninst;

        cmt_excp_flush  <= excp_flush_diff               ;
        cmt_ertn        <= ertn_flush_diff               ;
        cmt_csr_ecode   <= ws_csr_ecode_diff             ;
        cmt_tlbfill_en  <= tlbfill_en_diff               ;
        cmt_rand_index  <= rand_index_diff               ;

        trap            <= 0                        ;
        trap_code       <= regs[10][7:0]            ;
        cycleCnt        <= cycleCnt + 1             ;
        instrCnt        <= instrCnt + inst_valid_diff;
        regs_r[0]       <= regs[0]                  ;
        regs_r[1]       <= regs[1]                  ;
        regs_r[2]       <= regs[2]                  ;
        regs_r[3]       <= regs[3]                  ;
        regs_r[4]       <= regs[4]                  ;
        regs_r[5]       <= regs[5]                  ;
        regs_r[6]       <= regs[6]                  ;
        regs_r[7]       <= regs[7]                  ;
        regs_r[8]       <= regs[8]                  ;
        regs_r[9]       <= regs[9]                  ;
        regs_r[10]      <= regs[10]                 ;
        regs_r[11]      <= regs[11]                 ;
        regs_r[12]      <= regs[12]                 ;
        regs_r[13]      <= regs[13]                 ;
        regs_r[14]      <= regs[14]                 ;
        regs_r[15]      <= regs[15]                 ;
        regs_r[16]      <= regs[16]                 ;
        regs_r[17]      <= regs[17]                 ;
        regs_r[18]      <= regs[18]                 ;
        regs_r[19]      <= regs[19]                 ;
        regs_r[20]      <= regs[20]                 ;
        regs_r[21]      <= regs[21]                 ;
        regs_r[22]      <= regs[22]                 ;
        regs_r[23]      <= regs[23]                 ;
        regs_r[24]      <= regs[24]                 ;
        regs_r[25]      <= regs[25]                 ;
        regs_r[26]      <= regs[26]                 ;
        regs_r[27]      <= regs[27]                 ;
        regs_r[28]      <= regs[28]                 ;
        regs_r[29]      <= regs[29]                 ;
        regs_r[30]      <= regs[30]                 ;
        regs_r[31]      <= regs[31]                 ;
    end
end

reg [31:0] exceptionPC_reg;
reg [31:0] exceptioninst_reg;
reg cmt0_valid;
reg [31:0] cmt0_pc;
reg [31:0] cmt0_inst;
reg cmt_cnt_inst;
reg [63:0] cmt_timer_64;
reg cmt0_wen;
reg [7:0] cmt0_wdest;
reg [31:0] cmt0_wdata;
reg cmt_csr_rstat_en;
reg [31:0] cmt_csr_data;

reg cmt1_valid;
reg [31:0] cmt1_pc;
reg [31:0] cmt1_inst;
reg cmt1_wen;
reg [7:0] cmt1_wdest;
reg [31:0] cmt1_wdata;


reg cmt_tlbfill_en;
reg [31:0] cmt_rand_index;
// wire [31:0] pregs[0:67];
wire [31:0] regs[0:31];
wire time_jumpEn;
wire csr_rstat;
wire excp_valid;
wire [31:0] exceptionPC;
wire [31:0] exceptioninst;


assign regs[0] = pregs[reg_logic[0]]; // zero register
assign regs[1] = pregs[reg_logic[1]]; // ra register
assign regs[2] = pregs[reg_logic[2]]; // sp register
assign regs[3] = pregs[reg_logic[3]]; // gp register
assign regs[4] = pregs[reg_logic[4]]; // tp register
assign regs[5] = pregs[reg_logic[5]]; // t0 register
assign regs[6] = pregs[reg_logic[6]]; // t1 register
assign regs[7] = pregs[reg_logic[7]]; // t2 register
assign regs[8] = pregs[reg_logic[8]]; // s0 register
assign regs[9] = pregs[reg_logic[9]]; // s1 register
assign regs[10] = pregs[reg_logic[10]]; // a0 register
assign regs[11] = pregs[reg_logic[11]]; // a1 register
assign regs[12] = pregs[reg_logic[12]]; // a2 register
assign regs[13] = pregs[reg_logic[13]]; // a3 register
assign regs[14] = pregs[reg_logic[14]]; // a4 register
assign regs[15] = pregs[reg_logic[15]]; // a5 register
assign regs[16] = pregs[reg_logic[16]]; // a6 register
assign regs[17] = pregs[reg_logic[17]]; // a7 register
assign regs[18] = pregs[reg_logic[18]]; // s2 register
assign regs[19] = pregs[reg_logic[19]]; // s3 register
assign regs[20] = pregs[reg_logic[20]]; // s4 register
assign regs[21] = pregs[reg_logic[21]]; // s5 register
assign regs[22] = pregs[reg_logic[22]]; // s6 register
assign regs[23] = pregs[reg_logic[23]]; // s7 register
assign regs[24] = pregs[reg_logic[24]]; // s8 register
assign regs[25] = pregs[reg_logic[25]]; // s9 register
assign regs[26] = pregs[reg_logic[26]]; // s10 register
assign regs[27] = pregs[reg_logic[27]]; // s11 register
assign regs[28] = pregs[reg_logic[28]]; // t3 register
assign regs[29] = pregs[reg_logic[29]]; // t4 register
assign regs[30] = pregs[reg_logic[30]]; // t5 register
assign regs[31] = pregs[reg_logic[31]]; // t6 register


 
DifftestInstrCommit DifftestInstrCommit_0(
    .clock              (aclk           ),
    .coreid             (0              ),
    .index              (0              ),
    .valid              (cmt0_valid      ),
    .pc                 (cmt0_pc         ),
    .instr              (cmt0_inst       ),
    .skip               (0              ),
    .is_TLBFILL         (cmt_tlbfill_en ),
    .TLBFILL_index      (cmt_rand_index ),
    .is_CNTinst         (cmt_cnt_inst   ),
    .timer_64_value     (cmt_timer_64   ),
    .wen                (cmt0_wen        ),
    .wdest              (cmt0_wdest      ),
    .wdata              (cmt0_wdata      ),
    .csr_rstat          (cmt_csr_rstat_en),
    .csr_data           (cmt_csr_data   )
);
DifftestInstrCommit DifftestInstrCommit_1(
    .clock              (aclk           ),
    .coreid             (0              ),
    .index              (1              ),
    .valid              (cmt1_valid      ),
    .pc                 (cmt1_pc         ),
    .instr              (cmt1_inst       ),
    .skip               (0              ),
    .is_TLBFILL         (cmt_tlbfill_en ),
    .TLBFILL_index      (cmt_rand_index ),
    .is_CNTinst         (cmt_cnt_inst   ),
    .timer_64_value     (cmt_timer_64   ),
    .wen                (cmt1_wen        ),
    .wdest              (cmt1_wdest      ),
    .wdata              (cmt1_wdata      ),
    .csr_rstat          (1'b0           ), // cmt1 does not have csr_rstat
    .csr_data           (cmt_csr_data   )
);
reg cmt_excp_flush;
reg cmt_ertn;
reg [5:0] cmt_csr_ecode;
// reg [31:0] csr_estat_diff_0;


DifftestExcpEvent DifftestExcpEvent(
    .clock              (aclk           ),
    .coreid             (0              ),
    .excp_valid         (cmt_excp_flush ),
    .eret               (cmt_ertn       ),
    .intrNo             (csr_estat_diff_0[12:2]),
    .cause              (cmt_csr_ecode  ),
    .exceptionPC        (exceptionPC_reg),
    .exceptionInst      (exceptioninst_reg)
);

reg trap;
reg [7:0] trap_code;
reg [63:0] cycleCnt;
reg [63:0] instrCnt;
DifftestTrapEvent DifftestTrapEvent(
    .clock              (aclk           ),
    .coreid             (0              ),
    .valid              (trap           ),
    .code               (trap_code      ),
    .pc                 (cmt_pc         ),
    .cycleCnt           (cycleCnt       ),
    .instrCnt           (instrCnt       )
);

reg cmt_inst_st_en;
reg cmt_inst_ld_en_0;
reg [31:0] cmt_st_paddr;
reg [31:0] cmt_st_vaddr;
reg [31:0] cmt_st_data;
reg [31:0] cmt_ld_paddr_0;
reg [31:0] cmt_ld_vaddr_0;

reg cmt_inst_ld_en_1;
reg [31:0] cmt_ld_paddr_1;
reg [31:0] cmt_ld_vaddr_1;

DifftestStoreEvent DifftestStoreEvent(
    .clock              (aclk           ),
    .coreid             (0              ),
    .index              (0              ),
    .valid              (cmt_inst_st_en ),
    .storePAddr         (cmt_st_paddr   ),
    .storeVAddr         (cmt_st_vaddr   ),
    .storeData          (cmt_st_data    )
);

DifftestLoadEvent DifftestLoadEvent(
    .clock              (aclk           ),
    .coreid             (0              ),
    .index              (0              ),
    .valid              (cmt_inst_ld_en_0 ),
    .paddr              (cmt_ld_paddr_0   ),
    .vaddr              (cmt_ld_vaddr_0   )
);

DifftestLoadEvent DifftestLoadEvent1(
    .clock              (aclk           ),
    .coreid             (0              ),
    .index              (1              ),
    .valid              (cmt_inst_ld_en_1 ),
    .paddr              (cmt_ld_paddr_1   ),
    .vaddr              (cmt_ld_vaddr_1   )
);

wire [31:0] csr_crmd_diff_0;
wire [31:0] csr_prmd_diff_0;
wire [31:0] csr_ecfg_diff_0;
wire [31:0] csr_estat_diff_0;
wire [31:0] csr_era_diff_0;
wire [31:0] csr_badv_diff_0;
wire [31:0] csr_eentry_diff_0;
wire [31:0] csr_tlbidx_diff_0;
wire [31:0] csr_tlbehi_diff_0;
wire [31:0] csr_tlbelo0_diff_0;
wire [31:0] csr_tlbelo1_diff_0;
wire [31:0] csr_asid_diff_0;
wire [31:0] csr_pgdl_diff_0;
wire [31:0] csr_pgdh_diff_0;
wire [31:0] csr_save0_diff_0;
wire [31:0] csr_save1_diff_0;
wire [31:0] csr_save2_diff_0;
wire [31:0] csr_save3_diff_0;
wire [31:0] csr_tid_diff_0;
wire [31:0] csr_tcfg_diff_0;
wire [31:0] csr_tval_diff_0;
wire [31:0] csr_ticlr_diff_0;
wire [31:0] csr_llbctl_diff_0;
wire [31:0] csr_tlbrentry_diff_0;
wire [31:0] csr_dmw0_diff_0;
wire [31:0] csr_dmw1_diff_0;

DifftestCSRRegState DifftestCSRRegState(
    .clock              (aclk               ),
    .coreid             (0                  ),
    .crmd               (csr_crmd_diff_0    ),
    .prmd               (csr_prmd_diff_0    ),
    .euen               (0                  ),
    .ecfg               (csr_ecfg_diff_0    ),
    .estat              (csr_estat_diff_0   ),
    .era                (csr_era_diff_0     ),
    .badv               (csr_badv_diff_0    ),
    .eentry             (csr_eentry_diff_0  ),
    .tlbidx             (csr_tlbidx_diff_0  ),
    .tlbehi             (csr_tlbehi_diff_0  ),
    .tlbelo0            (csr_tlbelo0_diff_0 ),
    .tlbelo1            (csr_tlbelo1_diff_0 ),
    .asid               (csr_asid_diff_0    ),
    .pgdl               (csr_pgdl_diff_0    ),
    .pgdh               (csr_pgdh_diff_0    ),
    .save0              (csr_save0_diff_0   ),
    .save1              (csr_save1_diff_0   ),
    .save2              (csr_save2_diff_0   ),
    .save3              (csr_save3_diff_0   ),
    .tid                (csr_tid_diff_0     ),
    .tcfg               (csr_tcfg_diff_0    ),
    .tval               (csr_tval_diff_0    ),
    .ticlr              (csr_ticlr_diff_0   ),
    .llbctl             (csr_llbctl_diff_0  ),
    .tlbrentry          (csr_tlbrentry_diff_0),
    .dmw0               (csr_dmw0_diff_0    ),
    .dmw1               (csr_dmw1_diff_0    )
);


DifftestGRegState DifftestGRegState(
    .clock              (aclk       ),
    .coreid             (0          ),
    .gpr_0              (regs[0]    ),
    .gpr_1              (regs[1]    ),
    .gpr_2              (regs[2]    ),
    .gpr_3              (regs[3]    ),
    .gpr_4              (regs[4]    ),
    .gpr_5              (regs[5]    ),
    .gpr_6              (regs[6]    ),
    .gpr_7              (regs[7]    ),
    .gpr_8              (regs[8]    ),
    .gpr_9              (regs[9]    ),
    .gpr_10             (regs[10]   ),
    .gpr_11             (regs[11]   ),
    .gpr_12             (regs[12]   ),
    .gpr_13             (regs[13]   ),
    .gpr_14             (regs[14]   ),
    .gpr_15             (regs[15]   ),
    .gpr_16             (regs[16]   ),
    .gpr_17             (regs[17]   ),
    .gpr_18             (regs[18]   ),
    .gpr_19             (regs[19]   ),
    .gpr_20             (regs[20]   ),
    .gpr_21             (regs[21]   ),
    .gpr_22             (regs[22]   ),
    .gpr_23             (regs[23]   ),
    .gpr_24             (regs[24]   ),
    .gpr_25             (regs[25]   ),
    .gpr_26             (regs[26]   ),
    .gpr_27             (regs[27]   ),
    .gpr_28             (regs[28]   ),
    .gpr_29             (regs[29]   ),
    .gpr_30             (regs[30]   ),
    .gpr_31             (regs[31]   )
);
`endif
endmodule
