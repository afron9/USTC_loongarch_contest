module dcache #(
  parameter D_CACHE_LINE_NUM = 256, //cache行数
  parameter D_CACHE_LINE_SIZE = 4 //cache行大小
) (
  input  logic clk, rstn,
  input  logic valid_infer,
  input  logic valid_commit,
  input  logic [29-$clog2(D_CACHE_LINE_NUM)-$clog2(D_CACHE_LINE_SIZE):0] tag_infer,
  input  logic [29-$clog2(D_CACHE_LINE_NUM)-$clog2(D_CACHE_LINE_SIZE):0] tag_commit,
  input  logic [$clog2(D_CACHE_LINE_NUM)-1:0] index_infer,
  input  logic [$clog2(D_CACHE_LINE_NUM)-1:0] index_commit,
  input  logic [$clog2(D_CACHE_LINE_SIZE)-1:0] offset_infer,
  input  logic [$clog2(D_CACHE_LINE_SIZE)-1:0] offset_commit,
  input  logic [1:0] byte_offset_infer,
  input  logic [1:0] byte_offset_commit,
  input  logic [1:0] load_type_infer,
  input  logic [3:0] strb_commit,
  input  logic [31:0] wdata,
  input  logic cacop_en_commit,
  input  logic [1:0] cacop_code,//传到这里的cacop_code是第4、3位
  input  logic uncache,
  input  logic sign_extend_infer,
  input  logic refill_enable,
  input  logic replace_enable,
  input  logic [D_CACHE_LINE_SIZE*32-1:0] axi_rdata,//我希望转接桥能直接将数据组装好给我
  input  logic flush,
  input  logic [3:0] found_infer,
  input  logic [31:0] store_buffer_found_data,
  output logic [31:0] rdata,
  output logic rdata_valid,
  output logic [D_CACHE_LINE_SIZE*32-1:0] axi_wdata,//我希望转接桥能自己拆分数据
  output logic [31:0] axi_write_addr,
  output logic [31:0] axi_read_addr,
  output logic read_willing,
  output logic write_willing,
  output logic miss_infer, //一定要注意cache miss的时序，不能让它从状态机的组合逻辑出来
  output logic miss_commit,
  output logic finish_sb
);

  assign rdata_valid = valid_buf2_infer & ~miss_infer;
  assign finish_sb = valid_buf2_commit & ~miss_commit;

  logic cacop_en_commit;
  logic uncache_infer, uncache_commit, hit_infer, hit_commit, dirty_infer, dirty_commit;
  logic read_willing_infer, read_willing_commit, write_willing_infer, write_willing_commit;
  logic clear_miss_infer, clear_miss_commit;
  logic [2:0] index_sel_infer, index_sel_commit;
  //当index_sel_infer[1]和[2]为1时分别处于流水线补救的两个阶段
  logic bram_enable_infer;
  logic reserved_time_infer, reserved_time_commit;
  logic refill_enable_infer, refill_enable_commit, replace_enable_infer, replace_enable_commit;

  logic cacop_code0, cacop_code1, cacop_code2;
  logic cacop_code0_buf1, cacop_code1_buf1, cacop_code2_buf1;

  assign cacop_code0 = ~(|cacop_code[1:0]);
  assign cacop_code1 = ~cacop_code[1] & cacop_code[0];
  assign cacop_code2 = cacop_code[1] & ~cacop_code[0];

  assign cacop_code0_buf1 = ~(|cacop_code_buf1[1:0]);
  assign cacop_code1_buf1 = ~cacop_code_buf1[1] & cacop_code_buf1[0];
  assign cacop_code2_buf1 = cacop_code_buf1[1] & ~cacop_code_buf1[0];

  miss_arbitrate # (
    .WIDTH(32*D_CACHE_LINE_SIZE)
  )
  miss_arbitrate_inst (
    .read_willing_infer(read_willing_infer),
    .read_willing_commit(read_willing_commit),
    .write_willing_infer(write_willing_infer),
    .write_willing_commit(write_willing_commit),
    .addr_infer({tag_buf2_infer, index_buf2_infer, {($clog2(D_CACHE_LINE_SIZE)+2){1'b0}}}),
    .addr_commit({tag_buf2_commit, index_buf2_commit, {($clog2(D_CACHE_LINE_SIZE)+2){1'b0}}}),
    .refill_enable(refill_enable),
    .replace_enable(replace_enable),
    .axi_wdata_infer(axi_wdata_infer),
    .axi_wdata_commit(axi_wdata_commit),
    .read_willing(read_willing),
    .write_willing(write_willing),
    .refill_enable_infer(refill_enable_infer),
    .refill_enable_commit(refill_enable_commit),
    .replace_enable_infer(replace_enable_infer),
    .replace_enable_commit(replace_enable_commit),
    .axi_wdata(axi_wdata),
    .axi_write_addr(axi_write_addr),
    .axi_read_addr(axi_read_addr)
  );

  logic fsm_sel_valid_infer, fsm_sel_valid_commit, fsm_sel_uncache_infer, fsm_sel_uncache_commit;
  logic fsm_sel_cacop_en_commit;
  logic [4:0] fsm_sel_cacop_code_commit;

  assign fsm_sel_valid_infer = index_sel_infer[1] ? valid_buf1_infer : valid_infer;
  assign fsm_sel_valid_commit = index_sel_commit[1] ? valid_buf1_commit : valid_commit;
  assign fsm_sel_uncache_infer = index_sel_infer[1] ? uncache_buf1_infer : uncache_infer;
  assign fsm_sel_uncache_commit = index_sel_commit[1] ? uncache_buf1_commit : uncache_commit;
  assign fsm_sel_cacop_en_commit = index_sel_commit[1] ? cacop_en_buf1_commit : cacop_en_commit;
  assign fsm_sel_cacop_code_commit = index_sel_commit[1] ? cacop_code_buf1 : cacop_code;

  dcache_FSM  dcache_FSM_for_infer (
    .clk(clk),
    .rstn(rstn),
    .valid(fsm_sel_valid_infer),
    .uncache(fsm_sel_uncache_infer),
    .refill_enable(refill_enable_infer),
    .replace_enable(replace_enable_infer),
    .miss(miss_next_infer),
    .dirty(dirty_infer),
    .read_willing(read_willing_infer),
    .write_willing(write_willing_infer),
    .clear_miss(clear_miss_infer),
    .index_sel(index_sel_infer),
    .reserved_time(reserved_time_infer),
    .read_enable(bram_enable_infer)
  );

  dcache_FSM  dcache_FSM_for_commit (
    .clk(clk),
    .rstn(rstn),
    .valid(fsm_sel_valid_commit),
    .cacop_en(fsm_sel_cacop_en_commit),
    .uncache(fsm_sel_uncache_commit),
    .refill_enable(refill_enable_commit),
    .replace_enable(replace_enable_commit),
    .miss(miss_next_commit),
    .dirty(dirty_commit),
    .cacop_code(fsm_sel_cacop_code_commit),
    .read_willing(read_willing_commit),
    .write_willing(write_willing_commit),
    .clear_miss(clear_miss_commit),
    .index_sel(index_sel_commit),
    .reserved_time(reserved_time_commit)
  );

  logic miss_next_infer, miss_next_commit;
  logic miss_caused_by_cacop;

  assign miss_next_infer = index_sel_infer[0] ? (((~(|hit_infer) | uncache_buf1_infer) & ~load_need_byte_enough) & valid_buf1_infer) :
                                                (((~(|hit_infer) | uncache_buf2_infer) & ~load_need_byte_enough) & valid_buf2_infer);

  assign miss_next_commit = index_sel_commit[0] ? ((~(|hit_commit) | uncache_buf1_commit & ~load_need_byte_enough_reserved) & valid_buf1_commit) :
                                                  (((~(|hit_commit) | uncache_buf2_commit) & ~load_need_byte_enough_reserved) & valid_buf2_commit);

  always @(posedge clk) begin
    if (! rstn) miss_infer <= 1'b0;
    else if (miss_infer)
      if (clear_miss_infer) miss_infer <= 1'b0;
      else miss_infer <= 1'b1;
    else miss_infer <= miss_next_infer;

    if (! rstn) miss_commit <= 1'b0;
    else if (miss_commit)
      if (clear_miss_commit) miss_commit <= 1'b0;
      else miss_commit <= 1'b1;
    else miss_commit <= miss_next_commit | miss_caused_by_cacop;
  end
  
  logic uncache_buf1_infer, uncache_buf2_infer, uncache_buf1_commit, uncache_buf2_commit;
  logic valid_infer, valid_commit, valid_buf1_infer, valid_buf1_commit;
  logic [$clog2(D_CACHE_LINE_NUM)-1:0] index_buf1_infer, index_buf2_infer, index_buf1_commit, index_buf2_commit;
  logic [$clog2(D_CACHE_LINE_SIZE)-1:0] offset_buf1_infer, offset_buf2_infer, offset_buf1_commit, offset_buf2_commit;
  logic [31-$clog2(D_CACHE_LINE_NUM)-$clog2(D_CACHE_LINE_SIZE):0] tag_buf1_infer, tag_buf1_commit;
  logic [3:0] strb_buf1_commit, strb_buf2_commit;
  logic [31:0] wdata_buf1_commit, wdata_buf2_commit;
  logic cacop_en_buf1_infer, cacop_en_buf1_commit;
  logic byte_offset_buf1_infer, byte_offset_buf2_infer, load_type_buf1_infer, load_type_buf2_infer;
  logic sign_extend_buf1_infer, sign_extend_buf2_infer;
  logic [31:0] store_buffer_found_data_buf1_infer, store_buffer_found_data_buf2_infer;
  logic [3:0] found_buf1_infer, found_buf2_infer;
  logic load_need_byte_enough, load_need_byte_enough_reserved;
  logic [1:0] byte_offset_buf1_commit;
  logic [1:0] cacop_code_buf1;

  //缓存CPU发来的请求信息
  register # (
    .WIDTH(1+32+1+2+2+1+32+4)
  )
  request_buffer_1_infer (
    .clk(clk),
    .rstn(rstn | ~flush),
    .we(~miss_infer),
    .din({valid_infer, index_infer, offset_infer, tag_infer, uncache, byte_offset_infer, load_type_infer, 
          sign_extend_infer, store_buffer_found_data, found_infer}),
    .dout({valid_buf1_infer, index_buf1_infer, offset_buf1_infer, tag_buf1_infer, 
           uncache_buf1_infer, byte_offset_buf1_infer, load_type_buf1_infer, 
           sign_extend_buf1_infer, store_buffer_found_data_buf1_infer, found_buf1_infer})
  );

  //缓存CPU发来的请求信息
  register # (
    .WIDTH(1+32+32+4+1+1+2+2)
  )
  request_buffer_1_commit (
    .clk(clk),
    .rstn(rstn | ~flush),
    .we(~miss_commit),
    .din({valid_commit, index_commit, offset_commit, tag_commit, wdata, strb_commit, uncache_commit, cacop_en_commit, byte_offset_commit, cacop_code}),
    .dout({valid_buf1_commit, index_buf1_commit, offset_buf1_commit, tag_buf1_commit, wdata_buf1, strb_buf1_commit, uncache_buf1_commit, cacop_en_buf1_commit, byte_offset_buf1_commit, cacop_code_buf1})
  );

  //这里记录上上个周期的请求信息，为了得到miss时需要写入cache的地址，但是如果是uncache请求就不需要写入
  register # (
    .WIDTH($clog2(D_CACHE_LINE_NUM)+$clog2(D_CACHE_LINE_SIZE)+1+1+2+2+1+32+4+1)
  )
  request_buffer_2_infer (
    .clk(clk),
    .rstn(rstn),
    .we(~miss_infer),
    .din({index_buf1_infer, offset_buf1_infer, uncache_buf1_infer, use_table_data_infer, 
          byte_offset_buf1_infer, load_type_buf1_infer, sign_extend_buf1_infer,
          store_buffer_found_data_buf1_infer, found_buf1_infer, load_need_byte_enough}),
    .dout({index_buf2_infer, offset_buf2_infer, uncache_buf2_infer, use_table_data_reserved_infer,
           byte_offset_buf2_infer, load_type_buf2_infer, sign_extend_buf2_infer, 
           store_buffer_found_data_buf2_infer, found_buf2_infer, load_need_byte_enough_reserved})
  );

  register # (
    .WIDTH($clog2(D_CACHE_LINE_NUM)+$clog2(D_CACHE_LINE_SIZE)+32+4+1+1)
  )
  request_buffer_2_commit (
    .clk(clk),
    .rstn(rstn),
    .we(~miss_commit),
    .din({index_buf1_commit, offset_buf1_commit, wdata_buf1_commit, strb_buf1_commit, uncache_buf1_commit, use_table_data_commit}),
    .dout({index_buf2_commit, offset_buf2_commit, wdata_buf2_commit, strb_buf2_commit, uncache_buf2_commit, use_table_data_reserved_commit})
  );

  logic [$clog2(D_CACHE_LINE_NUM)-1:0] index_sel_value_dram_infer, index_sel_value_data_commit, index_sel_value_tagV_commit;
  logic [$clog2(D_CACHE_LINE_NUM)-1:0] index_sel_value_reg_infer, index_sel_value_reg_commit;
  logic [3:0] strb_sel_value_commit;
  logic [$clog2(D_CACHE_LINE_SIZE)-1:0] offset_sel_value_infer, offset_sel_value_commit;
  logic [31-$clog2(D_CACHE_LINE_NUM)-$clog2(D_CACHE_LINE_SIZE):0] tag_sel_value_infer, tag_sel_value_commit;
  logic [1:0] data_table_write_en_infer, data_table_write_en_commit, tagV_table_write_en_infer, tagV_table_write_en_commit, 
        dirty_table_write_en_infer, dirty_table_write_en_commit, use_table_write_en_infer, use_table_write_en_commit;
  logic [31:0] data_table_write_data_commit;
  logic [32-$clog2(D_CACHE_LINE_NUM)-$clog2(D_CACHE_LINE_SIZE):0] tagV_table_write_data_infer, tagV_table_write_data_commit;
  logic [1:0] use_table_data_reserved_infer, use_table_data_reserved_commit;
  logic [1:0] use_table_read_data_infer, use_table_read_data_commit;
  logic dirty_table_write_data_infer, dirty_table_write_data_commit;
  logic [1:0] dirty_table_read_data_infer, dirty_table_read_data_commit;
  logic cacop_operate_only_tag;
  logic [1:0] cacop_tagV_table_write_en;

  always @(*) begin
    if (index_sel_infer[0]) begin
      index_sel_value_dram_infer = index_infer;
      index_sel_value_reg_infer = index_buf1_infer;
      offset_sel_value_infer = offset_infer;
      tag_sel_value_infer = tag_buf1_infer;
      use_table_write_en_infer = {2{valid_buf1_infer & ~miss_infer & ~uncache_buf1_infer}} & hit_infer;
    end
    else if (index_sel_infer[1]) begin
      index_sel_value_dram_infer = index_buf1_infer;
      index_sel_value_reg_infer = index_buf1_infer;
      offset_sel_value_infer = offset_buf1_infer;
      tag_sel_value_infer = tag_buf1_infer;
      use_table_write_en_infer = {2{valid_buf1_infer & ~miss_infer & ~uncache_buf1_infer}} & hit_infer;
    end
    else begin
      index_sel_value_dram_infer = index_buf2_infer;
      index_sel_value_reg_infer = index_buf2_infer;
      offset_sel_value_infer = offset_buf2_infer;
      tag_sel_value_infer = tag_buf2_infer;
      use_table_write_en_infer = ~use_table_data_reserved_infer;
    end

    if (index_sel_commit[0]) begin
      index_sel_value_tagV_commit = index_commit;
      index_sel_value_data_commit = index_buf1_commit;
      index_sel_value_reg_commit = index_buf1_commit;
      strb_sel_value_commit = strb_commit;
      offset_sel_value_commit = offset_commit;
      tag_sel_value_commit = tag_commit;
      data_table_write_en_commit = {2{valid_buf1_commit & ~miss_commit & ~uncache_buf1_commit & hit_commit}} & use_table_data_commit & ~cacop_en_buf1_commit;
      data_table_write_data_commit = wdata;
      dirty_table_write_data_commit = 1'b1;
      use_table_write_en_commit = {2{valid_commit & ~miss_commit & ~uncache_commit}} & hit_commit & ~cacop_en_commit;
      cacop_operate_only_tag = cacop_en_commit & cacop_code0 & valid_commit;
      cacop_tagV_table_write_en = {byte_offset_commit[0], ~byte_offset_commit[0]};
    end
    else if (index_sel_commit[1]) begin
      index_sel_value_tagV_commit = index_buf1_commit;
      index_sel_value_data_commit = index_buf2_commit;
      index_sel_value_reg_commit = index_buf2_commit;
      strb_sel_value_commit = strb_buf1_commit;
      offset_sel_value_commit = offset_buf1_commit;
      tag_sel_value_commit = tag_buf1_commit;
      data_table_write_en_commit = {2{valid_buf1_commit & ~miss_commit & ~uncache_buf1_commit & hit_commit}} & use_table_data_commit & ~cacop_en_buf1_commit;
      data_table_write_data_commit = wdata_buf1_commit;
      dirty_table_write_data_commit = 1'b1;
      use_table_write_en_commit = {2{valid_buf1_commit & ~miss_commit & ~uncache_buf1_commit}} & hit_commit & ~cacop_en_buf1_commit;
      cacop_operate_only_tag = cacop_en_buf1_commit & cacop_code0_buf1 & valid_buf1_commit;
      cacop_tagV_table_write_en = {byte_offset_buf1_commit[0], ~byte_offset_buf1_commit[0]};
    end
    else begin
      index_sel_value_data_commit = index_buf2_commit;
      index_sel_value_tagV_commit = index_buf2_commit;
      index_sel_value_reg_commit = index_buf2_commit;
      strb_sel_value_commit = strb_buf2_commit;
      offset_sel_value_commit = offset_buf2_commit;
      tag_sel_value_commit = tag_buf2_commit;
      data_table_write_en_commit = {2{~uncache_buf2_commit}} & use_table_data_reserved_commit;
      data_table_write_data_commit = axi_rdata;
      dirty_table_write_data_commit = 1'b0;
      use_table_write_en_commit = ~use_table_data_reserved_commit;
      cacop_operate_only_tag = 1'b0;
      cacop_tagV_table_write_en = 2'b00;
    end
  end

  logic [31:0] read_data_way0, read_data_way1;

  assign data_table_write_en_infer = {2{index_sel_infer[2] & ~uncache_buf2_infer}} & use_table_data_reserved_infer;
  assign tagV_table_write_en_infer = data_table_write_en_infer;
  assign tagV_table_write_en_commit = cacop_operate_only_tag ? cacop_tagV_table_write_en : ({2{index_sel_commit[2] & ~uncache_buf2_commit}} & use_table_data_reserved_commit);
  assign tagV_table_write_data_infer = {1'b1, tag_buf2_infer};
  assign tagV_table_write_data_commit = cacop_operate_only_tag ? {(31-$clog2(D_CACHE_LINE_NUM)-$clog2(D_CACHE_LINE_SIZE)){1'b0}} : {1'b1, tag_buf2_commit};
  assign dirty_table_write_en_infer = {2{index_sel_infer[2] & ~uncache_buf2_infer}} & use_table_data_reserved_infer;
  assign dirty_table_write_data_infer = 1'b0;
  assign dirty_table_write_en_commit = data_table_write_en_commit;

  data_table # (
    .DEPTH(D_CACHE_LINE_NUM),
    .WIDTH(D_CACHE_LINE_SIZE * 32)
  )
  data_table_inst (
    .clk(clk),
    .infer_write_en(data_table_write_en_infer),
    .commit_write_en(data_table_write_en_commit),
    .en_infer(bram_enable_infer),
    .en_commit(data_table_write_en_commit),
    .infer_addr(index_sel_value_dram_infer),
    .infer_offset(offset_sel_value_infer),
    .infer_write_data(axi_rdata),
    .commit_addr(index_sel_value_data_commit),
    .commit_offset(offset_sel_value_commit),
    .commit_write_data(data_table_write_data_commit),
    .commit_strb(commit_strb),
    .read_data_way0(read_data_way0),
    .read_data_way1(read_data_way1)
  );

  tagV_table # (
    .WIDTH(33-$clog2(D_CACHE_LINE_NUM)-$clog2(D_CACHE_LINE_SIZE)),
    .DEPTH(D_CACHE_LINE_NUM)
  )
  tagV_table_inst (
    .clk(clk),
    .infer_write_en(tagV_table_write_en_infer),
    .commit_write_en(tagV_table_write_en_commit),
    .en_infer(bram_enable_infer),
    .en_commit(bram_enable_commit),
    .infer_addr(index_sel_value_dram_infer),
    .infer_write_data(tagV_table_write_data_infer),
    .infer_read_tag(tag_sel_value_infer),
    .commit_addr(index_sel_value_tagV_commit),
    .commit_write_data(tagV_table_write_data_commit),
    .commit_read_tag(tag_sel_value_commit),
    .cacop_operate_only_tag(cacop_operate_only_tag),
    .infer_hit(hit_infer),
    .commit_hit(hit_commit)
  );

  dirty_table # (
    .DEPTH(D_CACHE_LINE_NUM)
  )
  dirty_table_inst (
    .clk(clk),
    .rstn(rstn),
    .write_en_infer(dirty_table_write_en_infer),
    .infer_addr(index_sel_value_reg_infer),
    .write_en_commit(dirty_table_write_en_commit),
    .commit_addr(index_sel_value_reg_commit),
    .infer_write_data(dirty_table_write_data_infer),
    .commit_write_data(dirty_table_write_data_commit),
    .infer_read_data(dirty_table_read_data_infer),
    .commit_read_data(dirty_table_read_data_commit)
  );

  use_table # (
    .DEPTH(D_CACHE_LINE_NUM)
  )
  use_table_inst (
    .clk(clk),
    .rstn(rstn),
    .infer_write_en(use_table_write_en_infer),
    .commit_write_en(use_table_write_en_commit),
    .infer_addr(index_sel_value_reg_infer),
    .commit_addr(index_sel_value_reg_commit),
    .infer_use(use_table_data_infer),
    .commit_use(use_table_data_commit)
  );

  assign dirty_infer = use_table_read_data_infer[0] ? dirty_table_read_data_infer[0] : dirty_table_read_data_infer[1];
  assign dirty_commit = use_table_read_data_commit[0] ? dirty_table_read_data_commit[0] : dirty_table_read_data_commit[1];

  logic [31:0] rdata_sel_value, rdata_sel_value_buf, rdata_temp1, rdata_temp2, rdata_temp3;

  assign rdata_sel_value = hit_infer[0] ? read_data_way0 : read_data_way1;

  register # (
    .WIDTH(32)
  )
  register_inst (
    .clk(clk),
    .rstn(rstn),
    .we(~miss_infer),
    .din(rdata_sel_value),
    .dout(rdata_sel_value_buf)
  );

  assign rdata_temp1 = axi_rdata >> {offset_buf2_infer, 3'b000};
  assign rdata_temp2 = clear_miss_infer ? rdata_temp1 : rdata_sel_value_buf;

  always @(*) begin
    case (found_buf2_infer)
      4'b0000: rdata_temp3 = rdata_temp2; //没有找到
      4'b0001: rdata_temp3 = {rdata_temp2[31:8], store_buffer_found_data_buf2_infer[7:0]}; //找到第0个
      4'b0010: rdata_temp3 = {rdata_temp2[31:16], store_buffer_found_data_buf2_infer[15:8], rdata_temp2[7:0]}; //找到第1个
      4'b0100: rdata_temp3 = {rdata_temp2[31:24], store_buffer_found_data_buf2_infer[23:16], rdata_temp2[15:0]}; //找到第2个
      4'b1000: rdata_temp3 = {store_buffer_found_data_buf2_infer[31:24], rdata_temp2[23:0]}; //找到第3个
      4'b0011: rdata_temp3 = {rdata_temp2[31:16], store_buffer_found_data_buf2_infer[15:0]};
      4'b1100: rdata_temp3 = {store_buffer_found_data_buf2_infer[31:16], rdata_temp2[15:0]};
      4'b0101: rdata_temp3 = {rdata_temp2[31:24], store_buffer_found_data_buf2_infer[23:16], rdata_temp2[15:8], rdata_temp2[7:0]};
      4'b1010: rdata_temp3 = {store_buffer_found_data_buf2_infer[31:24], rdata_temp2[23:16], store_buffer_found_data_buf2_infer[15:8], rdata_temp2[7:0]};
      4'b0110: rdata_temp3 = {rdata_temp2[31:8], store_buffer_found_data_buf2_infer[23:16], rdata_temp2[15:0]};
      4'b1001: rdata_temp3 = {store_buffer_found_data_buf2_infer[31:24], rdata_temp2[23:8], store_buffer_found_data_buf2_infer[7:0]};
      4'b1011: rdata_temp3 = {store_buffer_found_data_buf2_infer[31:24], rdata_temp2[23:16], store_buffer_found_data_buf2_infer[15:0]};
      4'b1110: rdata_temp3 = {store_buffer_found_data_buf2_infer[31:8], rdata_temp2[7:0]};
      4'b1101: rdata_temp3 = {store_buffer_found_data_buf2_infer[31:16], rdata_temp2[15:7], store_buffer_found_data_buf2_infer[7:0]};
      4'b0111: rdata_temp3 = {rdata_temp2[31:24], store_buffer_found_data_buf2_infer[23:0]};
      default: rdata_temp3 = store_buffer_found_data_buf2_infer;
    endcase
  end

  always @(*) begin
    if (load_type_buf1_infer[1]) begin
      load_need_byte_enough = &found_buf1_infer;
    end
    else if (load_type_buf1_infer[0]) begin
      if (byte_offset_buf1_infer[1]) load_need_byte_enough = found_buf1_infer[3] & found_buf1_infer[2];
      else load_need_byte_enough = found_buf1_infer[1] & found_buf1_infer[0];
    end
    else begin
      case (byte_offset_buf1_infer)
        2'b00: load_need_byte_enough = found_buf1_infer[0];
        2'b01: load_need_byte_enough = found_buf1_infer[1];
        2'b10: load_need_byte_enough = found_buf1_infer[2];
        2'b11: load_need_byte_enough = found_buf1_infer[3];
      endcase
    end
  end

  always @(*) begin
    if (load_type_buf2_infer[1]) begin
      rdata = rdata_temp3;
    end
    else if (load_type_buf2_infer[0]) begin
      if (sign_extend_buf2_infer) begin
        if (byte_offset_buf2_infer[1]) rdata = {{16{rdata_temp3[31]}}, rdata_temp3[31:16]}; 
        else rdata = {{16{rdata_temp3[15]}}, rdata_temp3[15:0]};
      end
      else begin
        if (byte_offset_buf2_infer[1]) rdata = {16'b0, rdata_temp3[31:16]};
        else rdata = {16'b0, rdata_temp3[15:0]};
      end
    end
    else begin
      if (sign_extend_buf2_infer) begin
        case (byte_offset_buf2_infer)
          2'b00: rdata = {{24{rdata_temp3[31]}}, rdata_temp3[31:24]};
          2'b01: rdata = {{24{rdata_temp3[23]}}, rdata_temp3[23:16]};
          2'b10: rdata = {{24{rdata_temp3[15]}}, rdata_temp3[15:8]};
          2'b11: rdata = {{24{rdata_temp3[7]}}, rdata_temp3[7:0]};
        endcase
      end
      else begin
        case (byte_offset_buf2_infer)
          2'b00: rdata = {24'b0, rdata_temp3[31:24]};
          2'b01: rdata = {24'b0, rdata_temp3[23:16]};
          2'b10: rdata = {24'b0, rdata_temp3[15:8]};
          2'b11: rdata = {24'b0, rdata_temp3[7:0]};
        endcase
      end
    end
  end

endmodule