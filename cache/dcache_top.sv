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
  input logic         llbit_value,
  input logic         cacop_code,
  input logic         refill_enable,
  input logic         replace_enable,
  input logic  [31:0] axi_rdata,
  output logic [31:0] axi_wdata,
  output logic [31:0] axi_write_addr,
  output logic [31:0] axi_read_addr,
  output logic [31:0] rdata,
  output logic        read_willing,
  output logic        write_willing,
  output logic        rdata_valid,
  output logic        miss,
  output logic        exception_ADEF,
  output logic        enq_ready
);

  logic [1:0] load_type_infer, store_type_sb;
  logic       cacop_en_sb, sign_extend_infer, valid_infer, valid_sb, llbit;
  logic [29-$clog2(D_CACHE_LINE_NUM)-$clog2(D_CACHE_LINE_SIZE):0] tag, tag_sb;
  logic [$clog2(D_CACHE_LINE_NUM)-1:0] index, index_sb;
  logic [$clog2(D_CACHE_LINE_SIZE)-1:0] offset, offset_sb;
  logic [1:0] byte_offset, byte_offset_sb;
  logic finish;

  assign tag = addr[31:$clog2(D_CACHE_LINE_NUM)+$clog2(D_CACHE_LINE_SIZE)+2];
  assign index = addr[$clog2(D_CACHE_LINE_SIZE)+$clog2(D_CACHE_LINE_NUM)+1:$clog2(D_CACHE_LINE_SIZE)+2];
  assign offset = addr[$clog2(D_CACHE_LINE_SIZE)+1:2];
  assign byte_offset = addr[1:0];

  logic uncache;

  assign uncache = (CRMD_DA & ~(|CRMD_DATM)) | 
                   (CRMD_PG & (addr[31:29]==DMW0_VSEG & ((~(|CRMD_PLA) & DMW0_PLV0) | (&CRMD_PLA & DMW0_PLV3)))
                   | (addr[31:29]==DMW1_VSEG & ((~(|CRMD_PLA) & DMW1_PLV0) | (&CRMD_PLA & DMW1_PLV3)))) |
                   ~(|TLB_MAT);

  logic llbit_check;
  logic [3:0] found;
  logic [31:0] read_data;
  logic miss_infer, miss_commit;

  assign miss = miss_infer;

  always @(*) begin
    if (store_type_sb[1]) begin
      strb_sb = 4'b1111;
    end
    else if (store_type_sb[0]) begin
      if (byte_offset[1]) strb_sb = 4'b1100;
      else strb_sb = 4'b0011;
    end
    else begin
      strb_sb = 4'b0001 << byte_offset;
    end
  end

  assign exception_ADEF = ((load_type_infer[1] | store_type_sb[1]) & (|byte_offset)) | ((load_type_infer[0] | store_type_sb[0]) & byte_offset[0]);

  logic real_valid;

  assign real_valid = valid & ~exception_ADEF & (~cacop_en_sb | (cacop_code[0] & ~cacop_code[1] & ~cacop_code[2]));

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

  dcache # (
    .D_CACHE_LINE_NUM(`D_CACHE_LINE_NUM),
    .D_CACHE_LINE_SIZE(`D_CACHE_LINE_SIZE)
  )
  dcache_inst (
    .clk(clk),
    .rstn(rstn),
    .valid_infer(valid_infer),
    .valid_commit(valid_commit),
    .tag(tag),
    .index(index),
    .offset(offset),
    .byte_offset(byte_offset),
    .load_type_infer(load_type_infer),
    .strb_commit(strb_commit),
    .wdata(wdata),
    .cacop_en_commit(cacop_en_commit),
    .cacop_code(cacop_code),
    .uncache(uncache),
    .sign_extend_infer(sign_extend_infer),
    .refill_enable(refill_enable),
    .replace_enable(replace_enable),
    .axi_rdata(axi_rdata),
    .flush(flush),
    .found_infer(found),
    .store_buffer_found_data(read_data),
    .rdata(rdata),
    .rdata_valid(rdata_valid),
    .axi_wdata(axi_wdata),
    .axi_write_addr(axi_write_addr),
    .axi_read_addr(axi_read_addr),
    .read_willing(read_willing),
    .write_willing(write_willing),
    .miss(miss),
    .finish_sb(finish_sb)
  );

  store_buffer  store_buffer_inst (
    .clk(clk),
    .rstn(rstn),
    .lookup_addr(addr[31:2]),
    .lookup_valid(valid_infer),
    .enq_addr(addr),
    .enq_data(wdata),
    .enq_strb(strb_sb),
    .enq_valid(valid_sb),
    .enq_uncache(uncache),
    .enq_cacop(cacop_en_sb),
    .enq_llbit_check(llbit_check),
    .enq_cacop_code(cacop_code),
    .llbit_value(llbit_value),
    .commit(commit),
    .finish(finish),
    .flush(flush),
    .deq_ready(~miss_commit),
    .cacop_finish(cacop_finish),
    .deq_data(deq_data),
    .deq_addr(deq_addr),
    .deq_strb(deq_strb),
    .real_deq_valid(real_deq_valid),
    .deq_uncache(deq_uncache),
    .deq_cacop(deq_cacop),
    .deq_cacop_code(deq_cacop_code),
    .enq_ready(enq_ready),
    .read_data(read_data),
    .found(found),
    .handling_cacop(handling_cacop)
  );
  
endmodule