`timescale 1ns / 1ps
`define D_CACHE_LINE_NUM 256
`define D_CACHE_LINE_SIZE 4
`include "defs.vh"
module dcache_top (
  input  logic         clk, rstn,
  input  logic [13:0]  code,
  input  logic         valid,
  input  logic [31:0]  addr,
  input                flush,
  input  logic [31:0]  wdata,
  input  logic         commit,
  input  logic         uncache_buf1_infer,
  input  logic [19:0]  ptag_buf1_infer,
  input  logic [4:0]   cacop_code,
  input  logic         refill_enable,
  input  logic         replace_enable,
  input  logic [127:0] axi_rdata,
  input  logic [2:0]   rob_idx_in,
  input  logic [13:0]  rob_offset_in,
  input  logic [2:0]   rob_idx_lookup,
  input  logic [13:0]  rob_offset_lookup,
  input  logic         uncache_load_is_latest,
  input  logic         lower_read_willing,
  input  logic         lower_write_willing,
  input  logic         miss_icache,
  input  logic [`EXCEPT_WIDTH-1:0]  tlb_exception,
  input  logic         tlb_exception_found,
  output logic         enq_ready,
  output logic [127:0] axi_wdata,
  output logic [31:0]  axi_write_addr,
  output logic [31:0]  axi_read_addr,
  output logic [31:0]  rdata,
  output logic         read_willing,
  output logic         write_willing,
  output logic         rdata_valid,
  output logic         miss0,
  output logic         miss1,
  output logic [`EXCEPT_WIDTH-1:0]   mem_exception,
  output logic         handling_cacop,
  output logic         replay_uncache_load,
  output logic         fake_store_finish,
  output logic [2:0]   d_rsize,
  output logic [7:0]   d_rlen,
  output logic [2:0]   d_wsize,
  output logic [7:0]   d_wlen,
  output logic [3:0]   d_wstrb,
  output logic [19:0]  tag_buf1_infer,
  `ifdef  DIFFTEST_EN
  output logic [31:0]  error_badv_addr,
  `endif
  // output logic          exception_ALE_buf2,
  output logic         cacop_en_icache,
  output logic [1:0]   cacop_code_commit,
  output logic [1:0]   cacop_way_icache,
  output logic [5:0]   cacop_index_icache,
  output logic         valid_tlb,
  output logic         op
  // output logic [31:0]  addr_diff
);
   logic exception_ALE_buf2;

  logic finish_sb;
  logic [1:0] load_type_infer, store_type_sb;
  logic cacop_en_sb, sign_extend_infer, valid_infer, valid_sb;
  logic [29-$clog2(`D_CACHE_LINE_NUM)-$clog2(`D_CACHE_LINE_SIZE):0] tag_infer, tag_commit;
  logic [$clog2(`D_CACHE_LINE_NUM)-1:0] index_infer, index_commit;
  logic [$clog2(`D_CACHE_LINE_SIZE)-1:0] offset_infer, offset_commit;
  logic [1:0] byte_offset_infer, byte_offset_commit;
  logic cacop_finish;
  logic [4:0] deq_cacop_code;
  logic exception_ALE;
  logic [6:0] tlb_exception_buf2;
  logic deq_ready;

  assign cacop_way_icache = byte_offset_commit;

  assign cacop_index_icache = index_commit[7:2];

  assign deq_ready = ~miss_commit & (~((deq_cacop && (deq_cacop_code[1:0] == 2'b00)) & miss_icache));

  assign cacop_code_commit = deq_cacop_code[4:3];

  assign mem_exception = exception_ALE_buf2 ? `EXCEPT_WIDTH'b0010010 : tlb_exception_buf2;

  logic [31:0] wdata_commit;

  logic llbit_value;

  assign llbit_value = code[0];

  assign tag_infer = addr[31:$clog2(`D_CACHE_LINE_NUM)+$clog2(`D_CACHE_LINE_SIZE)+2];
  assign index_infer = addr[$clog2(`D_CACHE_LINE_SIZE)+$clog2(`D_CACHE_LINE_NUM)+1:$clog2(`D_CACHE_LINE_SIZE)+2];
  assign offset_infer = addr[$clog2(`D_CACHE_LINE_SIZE)+1:2];
  assign byte_offset_infer = addr[1:0];

  /*assign uncache = (CRMD_DA & ~(|CRMD_DATM)) | 
                   (CRMD_PG & (addr[31:29]==DMW0_VSEG & ((~(|CRMD_PLA) & DMW0_PLV0) | (&CRMD_PLA & DMW0_PLV3)))
                   | (addr[31:29]==DMW1_VSEG & ((~(|CRMD_PLA) & DMW1_PLV0) | (&CRMD_PLA & DMW1_PLV3)))) |
                   ~(|TLB_MAT);*/

  logic llbit_check;
  logic [3:0] found;
  logic [31:0] read_data;
  logic miss_commit;
  logic [3:0] strb_sb;
  logic deq_valid;
  logic cacop_en_icache_temp;

  assign cacop_en_icache = cacop_en_icache_temp;

  // always @(posedge clk) begin
  //   if (! rstn) cacop_en_icache_buf <= 1'b0;
  //   else if (cacop_en_icache_temp) cacop_en_icache_buf <= 1'b1;
  //   else if (miss_icache) cacop_en_icache_buf <= cacop_en_icache_buf;
  //   else cacop_en_icache_buf <= 1'b0;
  // end

  assign valid_commit = deq_valid & ~cacop_en_icache_temp;

  always @(*) begin
    if (store_type_sb[1]) begin
      strb_sb = 4'b1111;
    end
    else if (store_type_sb[0]) begin
      if (byte_offset_infer[1]) strb_sb = 4'b1100;
      else strb_sb = 4'b0011;
    end
    else begin
      strb_sb = 4'b0001 << byte_offset_infer;
    end
  end

  logic [31:0] enq_addr;
  logic [31:0] enq_data;
  `ifdef  DIFFTEST_EN
  assign error_badv_addr = enq_addr;
  `endif

  assign exception_ALE = ((load_type_infer[1] | store_type_sb[1]) & (|byte_offset_infer)) | ((load_type_infer[0] | store_type_sb[0]) & byte_offset_infer[0]);

  decode_cache  decode_cache_inst (
    .code(code),
    .valid(valid),
    .load_type_infer(load_type_infer),
    .store_type_sb(store_type_sb),
    .cacop_en_sb(cacop_en_sb),
    .sign_extend_infer(sign_extend_infer),
    .valid_infer(valid_infer),
    .valid_sb(valid_sb),
    .llbit_check(llbit_check)
  );

  logic valid_commit, enq_valid;
  logic [3:0] strb_commit, enq_strb;
  logic cacop_en_commit, enq_cacop, deq_cacop;
  logic uncache_commit, enq_uncache;
  logic [4:0] enq_cacop_code;
  logic enq_invalid_sc_w;
  logic [29:0] store_buffer_lookup_addr;
  logic invalid_sc_w_commit, invalid_sc_w_infer;
  logic empty_of_commit, empty_of_not_finish;

  assign cacop_en_commit = deq_cacop && (deq_cacop_code[1:0] == 2'b01) && deq_valid; 
  assign cacop_en_icache_temp = deq_cacop && (deq_cacop_code[1:0] == 2'b00) && deq_valid;

  assign invalid_sc_w_infer = llbit_check & ~llbit_value;

  dcache # (
    .D_CACHE_LINE_NUM(`D_CACHE_LINE_NUM),
    .D_CACHE_LINE_SIZE(`D_CACHE_LINE_SIZE)
  )
  dcache_inst (
    .clk(clk),
    .rstn(rstn),
    .valid_infer(valid_infer),
    .valid_sb(valid_sb),
    .valid_commit(valid_commit),
    .tag_infer(tag_infer),
    .tag_commit(tag_commit),
    .index_infer(index_infer),
    .index_commit(index_commit),
    .offset_infer(offset_infer),
    .offset_commit(offset_commit),
    .byte_offset_infer(byte_offset_infer),
    .byte_offset_commit(byte_offset_commit),
    .load_type_infer(load_type_infer),
    .strb_sb(strb_sb),
    .strb_commit(strb_commit),
    .wdata_sb(wdata),
    .wdata(wdata_commit),
    .cacop_en_sb(cacop_en_sb),
    .cacop_en_commit(cacop_en_commit),
    .cacop_code_sb(cacop_code),
    .cacop_code(cacop_code_commit),
    .uncache_commit(uncache_commit),
    .invalid_sc_w_infer(invalid_sc_w_infer),
    .invalid_sc_w_commit(invalid_sc_w_commit),
    .sign_extend_infer(sign_extend_infer),
    .refill_enable(refill_enable),
    .replace_enable(replace_enable),
    .axi_rdata(axi_rdata),
    .flush(flush),
    .found_infer(found),
    .store_buffer_found_data(read_data),
    .rob_idx_in(rob_idx_in),
    .rob_offset_in(rob_offset_in),
    .uncache_load_is_latest(uncache_load_is_latest),
    .rob_idx_lookup(rob_idx_lookup),
    .rob_offset_lookup(rob_offset_lookup),
    .empty_of_commit(empty_of_commit),
    .empty_of_not_finish(empty_of_not_finish),
    .exception_ALE(exception_ALE),
    .lower_read_willing(lower_read_willing),
    .lower_write_willing(lower_write_willing),
    .uncache_buf1_infer(uncache_buf1_infer),
    .ptag_buf1_infer(ptag_buf1_infer),
    .enq_ready(enq_ready),
    .tlb_exception(tlb_exception),
    .tlb_exception_found(tlb_exception_found),
    .rdata(rdata),
    .rdata_valid(rdata_valid),
    .axi_wdata(axi_wdata),
    .axi_write_addr(axi_write_addr),
    .axi_read_addr(axi_read_addr),
    .read_willing(read_willing),
    .write_willing(write_willing),
    .surface_miss_infer0(miss0),
    .surface_miss_infer1(miss1),
    .surface_miss_commit(miss_commit),
    .finish_sb(finish_sb),
    .cacop_finish(cacop_finish),
    .store_buffer_lookup_addr(store_buffer_lookup_addr),
    .enq_addr(enq_addr),
    .enq_valid(enq_valid),
    .enq_data(enq_data),
    .enq_strb(enq_strb),
    .enq_uncache(enq_uncache),
    .enq_cacop(enq_cacop),
    .enq_cacop_code(enq_cacop_code),
    .enq_invalid_sc_w(enq_invalid_sc_w),
    .replay_uncache_load(replay_uncache_load),
    .fake_store_finish(fake_store_finish),
    .exception_ALE_buf2(exception_ALE_buf2),
    .d_rsize(d_rsize),
    .d_rlen(d_rlen),
    .d_wsize(d_wsize),
    .d_wlen(d_wlen),
    .d_wstrb(d_wstrb),
    .tag_buf1_infer(tag_buf1_infer),
    // .addr_diff(addr_diff)
	  .tlb_exception_buf2(tlb_exception_buf2),
    .valid_tlb(valid_tlb),
    .op(op)
  );

  store_buffer  store_buffer_inst (
    .clk(clk),
    .rstn(rstn),
    .lookup_addr(store_buffer_lookup_addr),
    .enq_addr(enq_addr),
    .enq_data(enq_data),
    .enq_strb(enq_strb),
    .enq_valid(enq_valid),
    .enq_uncache(enq_uncache),
    .enq_cacop(enq_cacop),
    .enq_invalid_sc_w(enq_invalid_sc_w),
    .enq_cacop_code(enq_cacop_code),
    .commit(commit),
    .finish(finish_sb),
    .flush(flush),
    .deq_ready(deq_ready),
    .cacop_finish(cacop_finish),
    .deq_data(wdata_commit),
    .deq_addr({tag_commit, index_commit, offset_commit, byte_offset_commit}),
    .deq_strb(strb_commit),
    .deq_valid(deq_valid),//real的意思是排除掉了无效的SC.W
    .deq_uncache(uncache_commit),
    .deq_cacop(deq_cacop),
    .deq_cacop_code(deq_cacop_code),
    .deq_invalid_sc_w(invalid_sc_w_commit),
    .enq_ready(enq_ready),
    .read_data(read_data),
    .found(found),
    .handling_cacop(handling_cacop),
    .empty_of_commit(empty_of_commit),
    .empty_of_not_finish(empty_of_not_finish)
  );
  
endmodule