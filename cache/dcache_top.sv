`define D_CACHE_LINE_NUM 256
`define D_CACHE_LINE_SIZE 4

module dcache_top (
  input logic         clk, rstn,
  input logic  [13:0] code,
  input logic         valid,
  input logic  [31:0] addr,
  input               flush,
  input logic  [31:0] wdata,
  input logic         commit,
  input logic         CRMD_DA,
  input logic         CRMD_PG,
  input logic  [1:0]  CRMD_DATM,
  input logic  [2:0]  DMW0_VSEG,
  input logic  [2:0]  DMW1_VSEG,
  input logic  [1:0]  CRMD_PLV,
  input logic         DMW0_PLV0,
  input logic         DMW1_PLV0,
  input logic         DMW0_PLV3,
  input logic         DMW1_PLV3,
  input logic  [1:0]  TLB_MAT,
  output logic [31:0] rdata,
  output logic        rdata_valid,
  output logic        miss_infer,
  output logic        miss_sb
);

  logic [1:0] load_type_infer, store_type_sb;
  logic       cacop_en_sb, sign_extend_infer, valid_infer, valid_sb, llbit;
  logic [29-$clog2(D_CACHE_LINE_NUM)-$clog2(D_CACHE_LINE_SIZE):0] tag, tag_sb;
  logic [$clog2(D_CACHE_LINE_NUM)-1:0] index, index_sb;
  logic [$clog2(D_CACHE_LINE_SIZE)-1:0] offset, offset_sb;
  logic [1:0] byte_offset, byte_offset_sb;

  assign tag = addr[31:$clog2(D_CACHE_LINE_NUM)+$clog2(D_CACHE_LINE_SIZE)+2];
  assign index = addr[$clog2(D_CACHE_LINE_SIZE)+$clog2(D_CACHE_LINE_NUM)+1:$clog2(D_CACHE_LINE_SIZE)+2];
  assign offset = addr[$clog2(D_CACHE_LINE_SIZE)+1:2];
  assign byte_offset = addr[1:0];

  logic uncache;

  assign uncache = (CRMD_DA & ~(|CRMD_DATM)) | 
                   (CRMD_PG & (addr[31:29]==DMW0_VSEG & ((~(|CRMD_PLA) & DMW0_PLV0) | (&CRMD_PLA & DMW0_PLV3)))
                   | (addr[31:29]==DMW1_VSEG & ((~(|CRMD_PLA) & DMW1_PLV0) | (&CRMD_PLA & DMW1_PLV3)))) |
                   ~(|TLB_MAT);

  decode_cache  decode_cache_inst (
    .code(code),
    .valid(valid),
    .load_type_infer(load_type_infer),
    .store_type_sb(store_type_sb),
    .cacop_en_sb(cacop_en_sb),
    .sign_extend_infer(sign_extend_infer),
    .valid_infer(valid_infer),
    .valid_sb(valid_sb),
    .llbit(llbit)
  );

  dcache # (
    .D_CACHE_LINE_NUM(`D_CACHE_LINE_NUM),
    .D_CACHE_LINE_SIZE(`D_CACHE_LINE_SIZE)
  )
  dcache_inst (
    .clk(clk),
    .rstn(rstn),
    .valid_infer(valid_infer),
    .valid_sb(valid_sb),
    .tag(tag),
    .tag_sb(tag_sb),
    .index(index),
    .index_sb(index_sb),
    .offset(offset),
    .offset_sb(offset_sb),
    .llbit(llbit),
    .byte_offset(byte_offset),
    .byte_offset_sb(byte_offset_sb),
    .load_type_infer(load_type_infer),
    .store_type_sb(store_type_sb),
    .wdata(wdata),
    .cacop_en_sb(cacop_en_sb),
    .cacop_code(cacop_code),
    .uncache(uncache),
    .sign_extend_infer(sign_extend_infer),
    .refill_enable(refill_enable),
    .replace_enable(replace_enable),
    .axi_rdata(axi_rdata),
    .flush(flush),
    .commit(commit),
    .rdata(rdata),
    .axi_wdata(axi_wdata),
    .axi_write_addr(axi_write_addr),
    .axi_read_addr(axi_read_addr),
    .read_willing(read_willing),
    .write_willing(write_willing),
    .miss(miss),
    .exception_ADEF(exception_ADEF)
  );

  store_buffer  store_buffer_inst (
    .clk(clk),
    .rstn(rstn),
    .lookup_addr(lookup_addr),
    .lookup_valid(lookup_valid),
    .enq_addr(enq_addr),
    .enq_data(enq_data),
    .enq_strb(enq_strb),
    .enq_valid(enq_valid),
    .enq_uncache(enq_uncache),
    .commit(commit),
    .finish(finish),
    .flush(flush),
    .deq_ready(deq_ready),
    .deq_data(deq_data),
    .deq_addr(deq_addr),
    .deq_strb(deq_strb),
    .deq_valid(deq_valid),
    .deq_uncache(deq_uncache),
    .enq_ready(enq_ready),
    .read_data(read_data),
    .found(found)
  );
  
endmodule