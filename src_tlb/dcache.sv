module dcache #(
  parameter D_CACHE_LINE_NUM = 256, //cache行数
  parameter D_CACHE_LINE_SIZE = 4 //cache行大小
) (
  input  logic clk, rstn,
  input  logic valid_infer,
  input  logic valid_sb,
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
  input  logic [3:0] strb_sb,
  input  logic [3:0] strb_commit,
  input  logic [31:0] wdata_sb,
  input  logic [31:0] wdata,
  input  logic cacop_en_sb,
  input  logic cacop_en_commit,
  input  logic [4:0] cacop_code_sb,
  input  logic [1:0] cacop_code,//传到这里的cacop_code是第4、3位
  input  logic uncache_commit,
  input  logic invalid_sc_w_commit,
  input  logic invalid_sc_w_infer,
  input  logic sign_extend_infer,
  input  logic refill_enable,
  input  logic replace_enable,
  input  logic [D_CACHE_LINE_SIZE*32-1:0] axi_rdata,//我希望转接桥能直接将数据组装好给我
  input  logic flush,
  input  logic [3:0] found_infer,
  input  logic [31:0] store_buffer_found_data,
  input  logic [2:0] rob_idx_in,
  input  logic [13:0] rob_offset_in,
  input  logic uncache_load_is_latest,
  input  logic [2:0] rob_idx_lookup,
  input  logic [13:0] rob_offset_lookup,
  input  logic empty_of_commit,
  input  logic empty_of_not_finish,
  input  logic exception_ALE,
  input  logic lower_read_willing,
  input  logic lower_write_willing,
  input  logic uncache_buf1_infer,
  input  logic [19:0] ptag_buf1_infer,
  input  logic enq_ready,
  input  logic [6:0] tlb_exception,
  input  logic tlb_exception_found,
  output logic [31:0] rdata,
  output logic rdata_valid,
  output logic [D_CACHE_LINE_SIZE*32-1:0] axi_wdata,//我希望转接桥能自己拆分数据
  output logic [31:0] axi_write_addr,
  output logic [31:0] axi_read_addr,
  output logic read_willing,
  output logic write_willing,
  output logic surface_miss_infer0, //一定要注意cache miss的时序，不能让它从状态机的组合逻辑出来
  output logic surface_miss_infer1,
  output logic surface_miss_commit,
  output logic cacop_finish,
  output logic [29:0] store_buffer_lookup_addr,
  output logic [31:0] enq_addr,
  output logic enq_valid,
  output logic [31:0] enq_data,
  output logic [3:0] enq_strb,
  output logic enq_uncache,
  output logic enq_cacop,
  output logic [4:0] enq_cacop_code,
  output logic enq_invalid_sc_w,
  output logic replay_uncache_load,
  output logic fake_store_finish,
  output logic exception_ALE_buf2,
  output logic [2:0] d_rsize,
  output logic [7:0] d_rlen,
  output logic [2:0] d_wsize,
  output logic [7:0] d_wlen,
  output logic [3:0] d_wstrb,
  output logic [19:0] tag_buf1_infer,
  output logic finish_sb,

  output logic [6:0] tlb_exception_buf2,
  output logic valid_tlb,
  output logic op
);

  logic miss_infer, miss_commit;
  logic fake_miss1_infer, fake_miss1_commit;
  logic surface_miss_infer;
  logic handling_index_s2_infer, handling_index_s2_commit, handling_full_s2_infer;

  assign surface_miss_infer0 = surface_miss_infer;
  assign surface_miss_infer1 = surface_miss_infer;

  assign surface_miss_infer = miss_infer | fake_miss1_infer;
  assign surface_miss_commit = miss_commit | fake_miss1_commit;

  logic uncache_load_is_latest_buf1, uncache_load_is_latest_buf2;
  logic [2:0] rob_idx_buf1_in, rob_idx_buf2_in;
  logic [13:0] rob_offset_buf1_in, rob_offset_buf2_in;

  logic valid_buf2_infer, valid_buf2_commit, cacop_en_buf2_commit, valid_buf2_sb;
  logic have_flushed;
  logic flush_buf, flush_miss_buf;

  logic [2:0] d_rsize_infer;
  logic [3:0] d_wstrb_commit;

  always @(posedge clk) begin
    if (! rstn) flush_buf <= 1'b0;
    else flush_buf <= flush;
  end

  always @(posedge clk) begin
    if (! rstn) flush_miss_buf <= 1'b0;
    else if (flush) flush_miss_buf <= 1'b1;
    else if (miss_infer) flush_miss_buf <= flush_miss_buf;
    else flush_miss_buf <= 1'b0;
  end

  //assign rdata_valid = valid_buf2_infer & ~miss_infer & ~have_flushed & ~handling_index_s2_infer & ~handling_full_s3_infer;
  assign rdata_valid = valid_buf2_infer & ~miss_infer & ~have_flushed & ~handling_index_s2_infer & ~handling_full_s2_infer;
  assign finish_sb = valid_buf2_commit & ~miss_commit & ~handling_index_s2_commit;
  assign cacop_finish = finish_sb & cacop_en_buf2_commit;

  logic dirty_infer, dirty_commit;
  logic [1:0] hit_infer, hit_commit, v_infer, v_commit;
  logic read_willing_infer, read_willing_commit, write_willing_infer, write_willing_commit;
  logic clear_miss_infer, clear_miss_commit;
  logic [1:0] index_sel_infer, index_sel_commit, real_index_sel_commit;
  //当index_sel_infer[0]和[1]为1时分别处于流水线补救的两个阶段
  logic bram_enable_infer, bram_enable_commit;
  logic refill_enable_infer, refill_enable_commit, replace_enable_infer, replace_enable_commit;

  logic cacop_code0;
  logic cacop_code0_buf1, cacop_code1_buf1, cacop_code2_buf1;
  logic [1:0] cacop_code_buf1;

  logic valid_buf1_infer, valid_buf1_commit, valid_buf1_sb, invalid_sc_w_buf1_commit;
  logic [$clog2(D_CACHE_LINE_NUM)-1:0] index_buf1_infer, index_buf2_infer, index_buf1_commit, index_buf2_commit;
  logic [$clog2(D_CACHE_LINE_SIZE)-1:0] offset_buf1_infer, offset_buf2_infer, offset_buf1_commit, offset_buf2_commit;
  logic [29-$clog2(D_CACHE_LINE_NUM)-$clog2(D_CACHE_LINE_SIZE):0] tag_buf1_commit, tag_buf2_commit;
  logic [3:0] strb_buf1_commit, strb_buf2_commit;
  logic [31:0] wdata_buf1_sb, wdata_buf2_sb;
  logic [31:0] wdata_buf1_commit;
  logic cacop_en_buf1_commit;
  logic [1:0] byte_offset_buf1_infer, byte_offset_buf2_infer, load_type_buf1_infer, load_type_buf2_infer;
  logic [3:0] strb_buf1_sb, strb_buf2_sb;
  logic sign_extend_buf1_infer, sign_extend_buf2_infer;
  logic [1:0] byte_offset_buf1_commit, byte_offset_buf2_commit;
  logic cacop_en_buf1_sb, cacop_en_buf2_sb;
  logic [4:0] cacop_code_buf1_sb, cacop_code_buf2_sb;
  logic invalid_sc_w_buf1_infer, invalid_sc_w_buf2_infer;
  logic exception_ALE_buf1;

  logic [29-$clog2(D_CACHE_LINE_NUM)-$clog2(D_CACHE_LINE_SIZE):0] ptag_buf2_infer;

  logic [$clog2(D_CACHE_LINE_NUM)-1:0] index_sel_value_bram_infer, index_sel_value_data_commit, index_sel_value_tag_commit;
  logic [$clog2(D_CACHE_LINE_NUM)-1:0] index_sel_value_reg_infer, index_sel_value_reg_commit;
  logic [3:0] strb_sel_value_commit;
  logic [$clog2(D_CACHE_LINE_SIZE)-1:0] offset_sel_value_infer, offset_sel_value_commit;
  logic [1:0] data_table_write_en_infer, data_table_write_en_commit, tag_table_write_en_infer, tag_table_write_en_commit, 
        dirty_table_write_en_infer, dirty_table_write_en_commit, use_table_write_en_infer, use_table_write_en_commit,
        v_table_write_en_infer, v_table_write_en_commit;
  logic [31:0] data_table_write_data_commit;
  logic [29-$clog2(D_CACHE_LINE_NUM)-$clog2(D_CACHE_LINE_SIZE):0] tag_table_write_data_infer, tag_table_write_data_commit;
  logic [1:0] use_table_data_buf2_infer, use_table_data_buf2_commit;
  logic [1:0] use_table_data_infer, use_table_data_commit;
  logic dirty_table_write_data_infer, dirty_table_write_data_commit;
  logic [1:0] dirty_table_read_data_infer, dirty_table_read_data_commit;
  logic [1:0] dirty_table_read_data_buf2_infer, dirty_table_read_data_buf2_commit;
  logic cacop_operate_only_tag, cacop_operate_only_valid;
  logic [1:0] cacop_tag_table_write_en;
  logic v_table_write_data_infer, v_table_write_data_commit;

  logic [29-$clog2(D_CACHE_LINE_NUM)-$clog2(D_CACHE_LINE_SIZE):0] read_tag_way0_infer, read_tag_way1_infer;
  logic [29-$clog2(D_CACHE_LINE_NUM)-$clog2(D_CACHE_LINE_SIZE):0] read_tag_way0_buf2_infer, read_tag_way1_buf2_infer;
  logic [29-$clog2(D_CACHE_LINE_NUM)-$clog2(D_CACHE_LINE_SIZE):0] read_tag_way0_commit, read_tag_way1_commit;
  logic [29-$clog2(D_CACHE_LINE_NUM)-$clog2(D_CACHE_LINE_SIZE):0] read_tag_way0_buf2_commit, read_tag_way1_buf2_commit;
  logic [29-$clog2(D_CACHE_LINE_NUM)-$clog2(D_CACHE_LINE_SIZE):0] victim_tag_commit, victim_tag_infer;

  logic [31:0] read_data_way0, read_data_way1;
  logic [127:0] read_data_way0_infer, read_data_way1_infer, victim_data_infer;
  logic [127:0] read_data_way0_buf2_infer, read_data_way1_buf2_infer;
  logic [127:0] read_data_way0_commit, read_data_way1_commit, victim_data_commit;
  logic [127:0] read_data_way0_buf2_commit, read_data_way1_buf2_commit;

  logic lower_read_willing_infer, lower_read_willing_commit;
  logic lower_write_willing_infer, lower_write_willing_commit;

  logic [31:0] wdata_buf2_masked, wdata_buf1_masked;

  //logic former_index_sel0_commit;

  always @(posedge clk) begin
    if (! rstn | (~miss_infer)) have_flushed <= 1'b0;
    else if (flush) have_flushed <= 1'b1;
  end

  assign cacop_code0 = ~(|cacop_code[1:0]);

  assign cacop_code0_buf1 = ~(|cacop_code_buf1[1:0]);
  assign cacop_code1_buf1 = cacop_code_buf1[0];
  assign cacop_code2_buf1 = cacop_code_buf1[1];

  logic [31:0] axi_write_addr_commit, axi_read_addr_infer;
  logic uncache_buf2_infer, uncache_buf1_commit, uncache_buf2_commit;

  assign axi_read_addr_infer = uncache_buf2_infer ? {ptag_buf2_infer, index_buf2_infer, offset_buf2_infer, byte_offset_buf2_infer} : {ptag_buf2_infer, index_buf2_infer, {($clog2(D_CACHE_LINE_SIZE)+2){1'b0}}};
  assign axi_write_addr_commit = uncache_buf2_commit ? {tag_buf2_commit, index_buf2_commit, offset_buf2_commit, byte_offset_buf2_commit} : {victim_tag_commit, index_buf2_commit, {($clog2(D_CACHE_LINE_SIZE)+2){1'b0}}};

  logic [1:0] index_sel_for_read_infer, index_sel_for_read_commit;
  logic clear_dirty_infer, clear_dirty_commit;

  assign fake_store_finish = valid_buf2_sb & ~fake_miss1_infer;

  miss_arbitrate # (
    .WIDTH(32*D_CACHE_LINE_SIZE)
  )
  miss_arbitrate_inst (
    .clk(clk),
    .rstn(rstn),
    .read_willing_infer(read_willing_infer),
    .read_willing_commit(read_willing_commit),
    .write_willing_infer(write_willing_infer),
    .write_willing_commit(write_willing_commit),
    .addr_write_infer({victim_tag_infer, index_buf2_infer, {($clog2(D_CACHE_LINE_SIZE)+2){1'b0}}}),
    .addr_write_commit(axi_write_addr_commit),
    .addr_read_infer(axi_read_addr_infer),
    .addr_read_commit({tag_buf2_commit, index_buf2_commit, {($clog2(D_CACHE_LINE_SIZE)+2){1'b0}}}),
    .refill_enable(refill_enable),
    .replace_enable(replace_enable),
    .axi_wdata_infer(victim_data_infer),
    .axi_wdata_commit(victim_data_commit),
    .lower_read_willing(lower_read_willing),
    .lower_write_willing(lower_write_willing),
    .uncache_buf2_infer(uncache_buf2_infer),
    .uncache_buf2_commit(uncache_buf2_commit),
    .d_rsize_infer(d_rsize_infer),
    .d_wstrb_commit(d_wstrb_commit),
    .read_willing(read_willing),
    .write_willing(write_willing),
    .refill_enable_infer(refill_enable_infer),
    .refill_enable_commit(refill_enable_commit),
    .replace_enable_infer(replace_enable_infer),
    .replace_enable_commit(replace_enable_commit),
    .axi_wdata(axi_wdata),
    .axi_write_addr(axi_write_addr),
    .axi_read_addr(axi_read_addr),
    .lower_read_willing_infer(lower_read_willing_infer),
    .lower_read_willing_commit(lower_read_willing_commit),
    .lower_write_willing_infer(lower_write_willing_infer),
    .lower_write_willing_commit(lower_write_willing_commit),
    .d_rlen(d_rlen),
    .d_wlen(d_wlen),
    .d_rsize(d_rsize),
    .d_wstrb(d_wstrb)
  );

  logic miss_next_infer, miss_next_commit;
  logic former_miss_commit, former_miss_infer, former_former_miss_commit;
  logic able_complement_uncache_load;
  logic able_complement_cacop;

  assign able_complement_cacop = empty_of_not_finish;

  dcache_FSM_for_infer  dcache_FSM_for_infer (
    .clk(clk),
    .rstn(rstn),
    .uncache(uncache_buf2_infer & valid_buf2_infer & uncache_load_is_latest_buf2),
    .refill_enable(refill_enable_infer),
    .replace_enable(replace_enable_infer),
    .miss(miss_infer),
    .dirty(dirty_infer),
    .able_complement_uncache_load(able_complement_uncache_load),
    .lower_read_willing(lower_read_willing_infer),
    .lower_write_willing(lower_write_willing_infer),
    .enq_ready(enq_ready | ~(valid_buf2_sb & ~exception_ALE_buf2 & ~tlb_exception_found_buf2)),
    .no_clear_dirty_s3(no_clear_dirty_s3),
    .read_willing(read_willing_infer),
    .write_willing(write_willing_infer),
    .clear_miss(clear_miss_infer),
    .index_sel(index_sel_infer),
    .index_sel_for_read(index_sel_for_read_infer),
    .bram_enable(bram_enable_infer),
    .fake_miss1(fake_miss1_infer),
    .clear_dirty(clear_dirty_infer),
    .handling_index_s2(handling_index_s2_infer),
    .handling_full_s2(handling_full_s2_infer)
  );

  dcache_FSM_for_commit  dcache_FSM_for_commit (
    .clk(clk),
    .rstn(rstn),
    .cacop_en(cacop_en_buf2_commit),
    .uncache(uncache_buf2_commit & valid_buf2_commit),
    .refill_enable(refill_enable_commit),
    .replace_enable(replace_enable_commit),
    .miss(miss_commit),
    .dirty(dirty_commit),
    .able_complement_cacop(able_complement_cacop),
    .lower_read_willing(lower_read_willing_commit),
    .lower_write_willing(lower_write_willing_commit),
    .read_willing(read_willing_commit),
    .write_willing(write_willing_commit),
    .clear_miss(clear_miss_commit),
    .index_sel(index_sel_commit),
    .index_sel_for_read(index_sel_for_read_commit),
    .bram_enable(bram_enable_commit),
    .fake_miss1(fake_miss1_commit),
    .clear_dirty(clear_dirty_commit),
    .handling_index_s2(handling_index_s2_commit)
  );

  assign real_index_sel_commit = index_sel_commit;

  logic cacop_code1_dirty, cacop_code2_dirty;
  assign cacop_code1_dirty = byte_offset_buf1_commit[0] ? dirty_table_read_data_commit[1] : dirty_table_read_data_commit[0];
  assign cacop_code2_dirty = hit_commit[0] ? dirty_table_read_data_commit[0] : dirty_table_read_data_commit[1];

  assign replay_uncache_load = valid_buf2_infer & ~uncache_load_is_latest_buf2 & uncache_buf2_infer;

  assign miss_next_infer = (~(|hit_infer) | (uncache_buf1_infer & uncache_load_is_latest_buf1)) & valid_buf1_infer & ~exception_ALE_buf1 & ~fake_miss1_infer & ~flush & ~miss_infer & ~tlb_exception_found;
  assign miss_next_commit = (((~(|hit_commit) | (uncache_buf1_commit)) & ~cacop_en_buf1_commit) | (cacop_en_buf1_commit & ((cacop_code1_buf1 & cacop_code1_dirty) | (cacop_code2_buf1 & cacop_code2_dirty)))) & valid_buf1_commit & ~invalid_sc_w_buf1_commit & ~fake_miss1_commit;

  always @(posedge clk) begin
    if (! rstn | flush_buf) able_complement_uncache_load <= empty_of_commit;
    else if ((|(rob_idx_buf2_in & rob_idx_lookup)) & (|(rob_offset_buf2_in & rob_offset_lookup)) & ~flush) able_complement_uncache_load <= empty_of_commit;
    else if (uncache_buf1_infer & uncache_load_is_latest_buf1 & valid_buf1_infer) able_complement_uncache_load <= 1'b0;
  end

  always @(posedge clk) begin
    if (! rstn) miss_infer <= 1'b0;
    else if (miss_infer) miss_infer <= ~clear_miss_infer;
    else miss_infer <= miss_next_infer;

    if (! rstn) miss_commit <= 1'b0;
    else if (miss_commit) miss_commit <= ~clear_miss_commit;
    else miss_commit <= miss_next_commit;

    if (! rstn) former_miss_commit <= 1'b0;
    else former_miss_commit <= miss_commit;

    if (! rstn) former_former_miss_commit <= 1'b0;
    else former_former_miss_commit <= former_miss_commit;

    if (! rstn) former_miss_infer <= 1'b0;
    else former_miss_infer <= miss_infer;
  end

  logic tlb_exception_found_buf2;

  //缓存CPU发来的请求信息
  register # (
    .WIDTH(1+30+2+2+32+1+1+4+1+2+1+1+3+14+1+3)
  )
  request_buffer_1_infer (
    .clk(clk),
    .rstn(rstn & ~flush),
    .we(~(miss_infer | fake_miss1_infer)),
    .din({valid_infer, index_infer, offset_infer, tag_infer, byte_offset_infer, load_type_infer, 
          wdata_sb, sign_extend_infer, valid_sb, strb_sb, cacop_en_sb, cacop_code_sb, invalid_sc_w_infer,
          uncache_load_is_latest, rob_idx_in, rob_offset_in, exception_ALE}),
    .dout({valid_buf1_infer, index_buf1_infer, offset_buf1_infer, tag_buf1_infer, byte_offset_buf1_infer, load_type_buf1_infer, wdata_buf1_sb,
           sign_extend_buf1_infer, valid_buf1_sb, strb_buf1_sb, cacop_en_buf1_sb, cacop_code_buf1_sb, invalid_sc_w_buf1_infer,
           uncache_load_is_latest_buf1, rob_idx_buf1_in, rob_offset_buf1_in, exception_ALE_buf1})
  );

  //缓存CPU发来的请求信息
  register # (
    .WIDTH(1+1+30+32+4+1+2+2+1)
  )
  request_buffer_1_commit (
    .clk(clk),
    .rstn(rstn),
    .we(~(miss_commit | fake_miss1_commit)),
    .din({invalid_sc_w_commit, valid_commit, index_commit, offset_commit, tag_commit, wdata, strb_commit, cacop_en_commit, byte_offset_commit, cacop_code, uncache_commit}),
    .dout({invalid_sc_w_buf1_commit, valid_buf1_commit, index_buf1_commit, offset_buf1_commit, tag_buf1_commit, wdata_buf1_commit, strb_buf1_commit, cacop_en_buf1_commit, byte_offset_buf1_commit, cacop_code_buf1, uncache_buf1_commit})
  );

  //这里记录上上个周期的请求信息，为了得到miss时需要写入cache的地址，但是如果是uncache请求就不需要写入
  register # (
    .WIDTH(32+1+2+32+2+1+2+1+1+4+2+2+1+3+14+1+3+7+1)
  )
  request_buffer_2_infer (
    .clk(clk),
    .rstn(rstn & (~flush | miss_infer)),
    .we(~(miss_infer | fake_miss1_infer)),
    .din({ptag_buf1_infer, index_buf1_infer, offset_buf1_infer, uncache_buf1_infer, use_table_data_infer, wdata_buf1_sb,
          byte_offset_buf1_infer, load_type_buf1_infer, sign_extend_buf1_infer, dirty_table_read_data_infer, valid_buf1_infer, 
          valid_buf1_sb, strb_buf1_sb, cacop_en_buf1_sb, cacop_code_buf1_sb, invalid_sc_w_buf1_infer, uncache_load_is_latest_buf1, 
          rob_idx_buf1_in, rob_offset_buf1_in, exception_ALE_buf1, tlb_exception, tlb_exception_found}),
    .dout({ptag_buf2_infer, index_buf2_infer, offset_buf2_infer, uncache_buf2_infer, use_table_data_buf2_infer, wdata_buf2_sb,
           byte_offset_buf2_infer, load_type_buf2_infer, sign_extend_buf2_infer, dirty_table_read_data_buf2_infer, valid_buf2_infer, 
           valid_buf2_sb, strb_buf2_sb, cacop_en_buf2_sb, cacop_code_buf2_sb, invalid_sc_w_buf2_infer, uncache_load_is_latest_buf2, 
           rob_idx_buf2_in, rob_offset_buf2_in, exception_ALE_buf2, tlb_exception_buf2, tlb_exception_found_buf2})
  );

  register # (
    .WIDTH(30+32+4+1+2+1+1+2+2)
  )
  request_buffer_2_commit (
    .clk(clk),
    .rstn(rstn),
    .we(~(miss_commit | fake_miss1_commit)),
    .din({tag_buf1_commit, index_buf1_commit, strb_buf1_commit, uncache_buf1_commit ,byte_offset_buf1_commit,
          use_table_data_commit, valid_buf1_commit, cacop_en_buf1_commit, offset_buf1_commit, dirty_table_read_data_commit, wdata_buf1_masked}),
    .dout({tag_buf2_commit, index_buf2_commit, strb_buf2_commit, uncache_buf2_commit ,byte_offset_buf2_commit,
          use_table_data_buf2_commit, valid_buf2_commit, cacop_en_buf2_commit, offset_buf2_commit, dirty_table_read_data_buf2_commit, wdata_buf2_masked})
  );

  logic [$clog2(D_CACHE_LINE_NUM)-1:0] index_sel_value_tag_commit_temp;

  logic no_clear_dirty_s1, no_clear_dirty_s2, no_clear_dirty_s3;
  logic no_clear_dirty_s1_buf, no_clear_dirty_s2_buf;

  always @(posedge clk) begin
    if (! rstn | flush) no_clear_dirty_s1_buf <= 1'b0;
    else no_clear_dirty_s1_buf <= no_clear_dirty_s1;


    if (! rstn | flush) no_clear_dirty_s2_buf <= 1'b0;
    else no_clear_dirty_s2_buf <= no_clear_dirty_s2;
  end

  assign no_clear_dirty_s1 = (index_infer == index_buf2_commit) && miss_commit;
  assign no_clear_dirty_s2 = no_clear_dirty_s1_buf || ((index_buf1_infer == index_buf2_commit) && miss_commit);
  assign no_clear_dirty_s3 = no_clear_dirty_s2_buf || ((index_buf2_infer == index_buf2_commit) && miss_commit);

  always @(*) begin
    case (index_sel_infer)
      2'b01: begin
        use_table_write_en_infer = 2'b00;
      end
      2'b10: begin
        use_table_write_en_infer = ~use_table_data_buf2_infer & {2{~uncache_buf2_infer}};
      end
      default: begin
        use_table_write_en_infer = {2{valid_buf1_infer & ~miss_infer & ~uncache_buf1_infer & ~exception_ALE_buf1 & ~tlb_exception_found}} & hit_infer;
      end
    endcase

    case (index_sel_for_read_infer)
      2'b01: begin
        index_sel_value_bram_infer = index_buf1_infer;
        offset_sel_value_infer = offset_buf1_infer;
      end
      2'b10: begin
        index_sel_value_bram_infer = index_buf2_infer;
        offset_sel_value_infer = offset_buf2_infer;
      end
      default: begin
        index_sel_value_bram_infer = index_infer;
        offset_sel_value_infer = offset_buf1_infer;
      end
    endcase

    case (real_index_sel_commit)
      2'b01: begin
        data_table_write_en_commit = 2'b00;
        use_table_write_en_commit = 2'b00;
        cacop_operate_only_tag = cacop_en_buf1_commit & cacop_code0_buf1 & valid_buf1_commit;
        cacop_tag_table_write_en = {byte_offset_buf1_commit[0], ~byte_offset_buf1_commit[0]};
      end 
      2'b10: begin
        data_table_write_en_commit = {2{~uncache_buf2_commit}} & ~use_table_data_buf2_commit;
        use_table_write_en_commit = ~use_table_data_buf2_commit & {2{~uncache_buf2_commit}};
        cacop_operate_only_tag = 1'b0;
        cacop_tag_table_write_en = 2'b00;
      end
      default: begin
        data_table_write_en_commit = {2{valid_buf1_commit & ~miss_commit & ~uncache_buf1_commit & ~cacop_en_buf1_commit & ~invalid_sc_w_buf1_commit}} & hit_commit;
        use_table_write_en_commit = {2{valid_buf1_commit & ~miss_commit & ~uncache_buf1_commit & ~invalid_sc_w_buf1_commit & ~cacop_en_buf1_commit}} & hit_commit;
        cacop_operate_only_tag = cacop_en_commit & cacop_code0 & valid_commit;
        cacop_tag_table_write_en = {byte_offset_commit[0], ~byte_offset_commit[0]};
      end
    endcase

    case (index_sel_for_read_commit)
      2'b01: begin
        index_sel_value_tag_commit_temp = index_buf1_commit;
      end
      2'b10: begin
        index_sel_value_tag_commit_temp = index_buf2_commit;
      end
      default: begin
        index_sel_value_tag_commit_temp = index_commit;
      end
    endcase

    case ({index_sel_commit, clear_dirty_commit})
      3'b001: begin
        dirty_table_write_en_commit = ~use_table_data_buf2_commit & {2{~uncache_buf2_commit}};
        dirty_table_write_data_commit = 1'b0;
      end
      3'b010: begin
        dirty_table_write_en_commit = 2'b00;
        dirty_table_write_data_commit = 1'b0;
      end
      3'b100: begin
        dirty_table_write_en_commit = {2{~uncache_buf2_commit}} & ~use_table_data_buf2_commit;
        dirty_table_write_data_commit = 1'b1;
      end
      default: begin
        dirty_table_write_en_commit = {2{valid_buf1_commit & ~miss_commit & ~uncache_buf1_commit & ~cacop_en_buf1_commit & ~invalid_sc_w_buf1_commit}} & hit_commit;
        dirty_table_write_data_commit = 1'b1;
      end
    endcase
  end

  always @(posedge clk) begin
    if (~former_miss_commit) victim_data_commit <= uncache_buf2_commit ? {96'b0, wdata_buf2_masked} : former_former_miss_commit ? (use_table_data_buf2_commit[0] ? read_data_way1_buf2_commit : read_data_way0_buf2_commit) : (use_table_data_buf2_commit[0] ? read_data_way1_commit : read_data_way0_commit);

    if (~former_miss_commit) victim_tag_commit <= uncache_buf2_commit ? tag_buf2_commit : (use_table_data_buf2_commit[1] ? read_tag_way0_buf2_commit : read_tag_way1_buf2_commit);

    if (~former_miss_infer) begin
      victim_data_infer <= use_table_data_buf2_infer[0] ? read_data_way1_buf2_infer : read_data_way0_buf2_infer;
      victim_tag_infer <= use_table_data_buf2_infer[1] ? read_tag_way0_buf2_infer : read_tag_way1_buf2_infer; 
    end 
  end

  logic [1:0] cacop_v_table_write_en;

  logic axi_forbid_serious, axi_forbid;

  logic [1:0] dirty_for_conflict_infer_for_abort;
  logic [1:0] dirty_for_conflict_infer_for_enable;

  assign dirty_for_conflict_infer_for_enable = {2{index_sel_infer[1] & ~uncache_buf2_infer}} & dirty_table_read_data_infer;

  always @(posedge clk) begin
    if (! rstn) dirty_for_conflict_infer_for_abort <= 2'b0;
    else if (index_sel_infer[1] & ~uncache_buf2_infer) dirty_for_conflict_infer_for_abort <= dirty_table_read_data_infer;
  end

  logic miss_commit_buf_for_conflict;

  logic miss_commit_buf;

  always @(posedge clk) begin
    if (! rstn) miss_commit_buf <= 1'b0;
    else miss_commit_buf <= miss_commit;
  end

  always @(posedge clk) begin
    if (! rstn) miss_commit_buf_for_conflict <= 1'b0;
    else if (miss_next_infer) miss_commit_buf_for_conflict <= miss_commit | ~miss_commit_buf;
  end

  always @(*) begin                 
    if (use_table_data_buf2_infer[0] ^ miss_commit_buf_for_conflict) begin
      axi_forbid = dirty_for_conflict_infer_for_enable[0];
      axi_forbid_serious = dirty_for_conflict_infer_for_abort[0] && read_tag_way0_infer == ptag_buf2_infer;
    end
    else begin
      axi_forbid = dirty_for_conflict_infer_for_enable[1];
      axi_forbid_serious = dirty_for_conflict_infer_for_abort[1] && read_tag_way1_infer == ptag_buf2_infer;
    end
  end

  //assign axi_forbid = use_table_data_buf2_infer[0] ? dirty_for_conflict_infer[1] : dirty_for_conflict_infer[0];
  //assign axi_forbid_serious = use_table_data_buf2_infer[0] ? (dirty_for_conflict_infer[1] && read_tag_way1_infer == ptag_buf2_infer) : (dirty_for_conflict_infer[0] && read_tag_way0_infer == ptag_buf2_infer);

  assign index_sel_value_data_commit = index_sel_for_read_commit[1] ? index_buf2_commit : index_buf1_commit;
  assign index_sel_value_reg_infer = index_sel_for_read_infer[1] | clear_dirty_infer ? index_buf2_infer : index_buf1_infer;
  assign index_sel_value_reg_commit = index_sel_for_read_commit[1] | clear_dirty_commit ? index_buf2_commit : index_buf1_commit;
  //assign index_sel_value_tag_commit = cacop_operate_only_tag ? index_buf1_commit : index_sel_value_tag_commit_temp;
  assign index_sel_value_tag_commit = index_sel_value_tag_commit_temp;
  assign strb_sel_value_commit = real_index_sel_commit[1] ? strb_buf2_commit : strb_buf1_commit;
  assign offset_sel_value_commit = offset_buf1_commit;
  assign data_table_write_en_infer = {2{index_sel_infer[1] & ~uncache_buf2_infer & ~axi_forbid}} & ~use_table_data_buf2_infer;
  assign data_table_write_data_commit = wdata_buf1_masked;
  assign tag_table_write_en_infer = data_table_write_en_infer;
  assign v_table_write_en_infer = data_table_write_en_infer;
  assign v_table_write_data_infer = 1'b1;
  assign v_table_write_en_commit = cacop_operate_only_valid ? cacop_v_table_write_en : ({2{real_index_sel_commit[1] & ~uncache_buf2_commit}} & ~use_table_data_buf2_commit);
  assign cacop_v_table_write_en = cacop_code1_buf1 ? {byte_offset_buf1_commit[0], ~byte_offset_buf1_commit[0]} : hit_commit;
  assign v_table_write_data_commit = cacop_operate_only_valid ? 1'b0 : 1'b1;
  assign cacop_operate_only_valid = cacop_en_buf1_commit & (cacop_code1_buf1 | (cacop_code2_buf1 & |hit_commit)) & valid_buf1_commit;
  assign tag_table_write_en_commit = cacop_operate_only_tag ? cacop_tag_table_write_en : ({2{real_index_sel_commit[1] & ~uncache_buf2_commit}} & ~use_table_data_buf2_commit);
  assign tag_table_write_data_infer = ptag_buf2_infer;
  assign tag_table_write_data_commit = cacop_operate_only_tag ? {(30-$clog2(D_CACHE_LINE_NUM)-$clog2(D_CACHE_LINE_SIZE)){1'b0}} : tag_buf2_commit;
  assign dirty_table_write_en_infer = {2{clear_dirty_infer & ~uncache_buf2_infer}} & ~use_table_data_buf2_infer;
  assign dirty_table_write_data_infer = 1'b0;

  logic [127:0] axi_rdata_processed;

  always @(*) begin
    case (strb_buf1_commit)
      4'b0001: wdata_buf1_masked = {24'b0, wdata_buf1_commit[7:0]};
      4'b0010: wdata_buf1_masked = {16'b0, wdata_buf1_commit[7:0], 8'b0};
      4'b0100: wdata_buf1_masked = {8'b0, wdata_buf1_commit[7:0], 16'b0};
      4'b1000: wdata_buf1_masked = {wdata_buf1_commit[7:0], 24'b0};
      4'b0011: wdata_buf1_masked = {16'b0, wdata_buf1_commit[15:0]};
      4'b1100: wdata_buf1_masked = {wdata_buf1_commit[15:0], 16'b0};
      default: wdata_buf1_masked = wdata_buf1_commit;
    endcase
  end

  always @(*) begin
    case (offset_buf2_commit)
      2'b00: axi_rdata_processed = {axi_rdata[127:32], {{8{~strb_buf2_commit[3]}} & axi_rdata[31:24], {8{~strb_buf2_commit[2]}} & axi_rdata[23:16], {8{~strb_buf2_commit[1]}} & axi_rdata[15:8], {8{~strb_buf2_commit[0]}} & axi_rdata[7:0]} | wdata_buf2_masked};
      2'b01: axi_rdata_processed = {axi_rdata[127:64], {{8{~strb_buf2_commit[3]}} & axi_rdata[63:56], {8{~strb_buf2_commit[2]}} & axi_rdata[55:48], {8{~strb_buf2_commit[1]}} & axi_rdata[47:40], {8{~strb_buf2_commit[0]}} & axi_rdata[39:32]} | wdata_buf2_masked, axi_rdata[31:0]};
      2'b10: axi_rdata_processed = {axi_rdata[127:96], {{8{~strb_buf2_commit[3]}} & axi_rdata[95:88], {8{~strb_buf2_commit[2]}} & axi_rdata[87:80], {8{~strb_buf2_commit[1]}} & axi_rdata[79:72], {8{~strb_buf2_commit[0]}} & axi_rdata[71:64]} | wdata_buf2_masked, axi_rdata[63:0]};
      default: axi_rdata_processed = {{{8{~strb_buf2_commit[3]}} & axi_rdata[127:120], {8{~strb_buf2_commit[2]}} & axi_rdata[119:112], {8{~strb_buf2_commit[1]}} & axi_rdata[111:104], {8{~strb_buf2_commit[0]}} & axi_rdata[103:96]} | wdata_buf2_masked, axi_rdata[95:0]};
    endcase
  end

  data_table_dcache # (
    .DEPTH(D_CACHE_LINE_NUM),
    .WIDTH(D_CACHE_LINE_SIZE * 32)
  )
  data_table_inst (
    .clk(clk),
    .infer_write_en(data_table_write_en_infer),
    .commit_write_en(data_table_write_en_commit),
    .en_infer(bram_enable_infer),
    .en_commit(bram_enable_commit),
    .infer_addr(index_sel_value_bram_infer),
    .infer_offset(offset_sel_value_infer),
    .infer_write_data(axi_rdata),
    .commit_addr(index_sel_value_data_commit),
    .commit_offset(offset_sel_value_commit),
    .commit_write_data(data_table_write_data_commit),
    .commit_axi_data(axi_rdata_processed),
    .from_axi(real_index_sel_commit[1]),
    .commit_strb(strb_sel_value_commit),
    .read_data_way0(read_data_way0),
    .read_data_way1(read_data_way1),
    .read_data_way0_infer(read_data_way0_infer),
    .read_data_way1_infer(read_data_way1_infer),
    .read_data_way0_commit(read_data_way0_commit),
    .read_data_way1_commit(read_data_way1_commit)
  );

  tag_table_dcache # (
    .WIDTH(30-$clog2(D_CACHE_LINE_NUM)-$clog2(D_CACHE_LINE_SIZE)),
    .DEPTH(D_CACHE_LINE_NUM)
  )
  tag_table_inst (
    .clk(clk),
    .infer_write_en(tag_table_write_en_infer),
    .commit_write_en(tag_table_write_en_commit),
    .en_infer(bram_enable_infer),
    .en_commit(bram_enable_commit),
    .infer_addr(index_sel_value_bram_infer),
    .infer_write_data(tag_table_write_data_infer),
    .commit_addr(index_sel_value_tag_commit),
    .commit_write_data(tag_table_write_data_commit),
    .infer_douta_tag_way0(read_tag_way0_infer),
    .infer_douta_tag_way1(read_tag_way1_infer),
    .commit_douta_tag_way0(read_tag_way0_commit),
    .commit_douta_tag_way1(read_tag_way1_commit)
  );

  v_table_dcache # (
    .DEPTH(D_CACHE_LINE_NUM)
  )
  v_table_dcache_inst (
    .clk(clk),
    .rstn(rstn),
    .write_en_infer(v_table_write_en_infer),
    .write_en_commit(v_table_write_en_commit),
    .write_data_infer(v_table_write_data_infer),
    .write_data_commit(v_table_write_data_commit),
    .addr_infer(index_sel_value_reg_infer),
    .addr_commit(index_sel_value_reg_commit),
    .v_infer(v_infer),
    .v_commit(v_commit)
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

  use_table_dcache # (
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

  // always @(posedge clk) begin
  //   if (! rstn) former_index_sel0_commit <= 1'b0;
  //   former_index_sel0_commit <= index_sel_commit[0];
  // end

  assign hit_infer[0] = (read_tag_way0_infer == ptag_buf1_infer) & v_infer[0]; 
  assign hit_infer[1] = (read_tag_way1_infer == ptag_buf1_infer) & v_infer[1];
  assign hit_commit[0] = (read_tag_way0_commit == tag_buf1_commit) & v_commit[0];
  assign hit_commit[1] = (read_tag_way1_commit == tag_buf1_commit) & v_commit[1];

  assign dirty_infer = use_table_data_buf2_infer[0] ? dirty_table_read_data_buf2_infer[1] : dirty_table_read_data_buf2_infer[0];
  assign dirty_commit = use_table_data_buf2_commit[0] ? dirty_table_read_data_buf2_commit[1] : dirty_table_read_data_buf2_commit[0];

  logic [31:0] rdata_sel_value, rdata_sel_value_buf2, rdata_temp1, rdata_temp2, rdata_temp3;

  logic [31:0] read_data_way0_buf2, read_data_way1_buf2;

  always @(*) begin//前递
    if (hit_infer[0]) begin
      if (tag_buf1_infer == tag_buf2_commit && index_buf1_infer == index_buf2_commit && offset_buf1_infer == offset_buf2_commit) 
        rdata_sel_value = {(read_data_way0[31:24] & {8{~strb_buf2_commit[3]}}) | (wdata_buf2_masked[31:24] & {8{strb_buf2_commit[3]}}), 
                           (read_data_way0[23:16] & {8{~strb_buf2_commit[2]}}) | (wdata_buf2_masked[23:16] & {8{strb_buf2_commit[2]}}), 
                           (read_data_way0[15:8] & {8{~strb_buf2_commit[1]}}) | (wdata_buf2_masked[15:8] & {8{strb_buf2_commit[1]}}), 
                           (read_data_way0[7:0] & {8{~strb_buf2_commit[0]}}) | (wdata_buf2_masked[7:0] & {8{strb_buf2_commit[0]}})}; 
      else rdata_sel_value = read_data_way0;
    end
    else begin
      if (tag_buf1_infer == tag_buf2_commit && index_buf1_infer == index_buf2_commit && offset_buf1_infer == offset_buf2_commit) 
        rdata_sel_value = {(read_data_way1[31:24] & {8{~strb_buf2_commit[3]}}) | (wdata_buf2_masked[31:24] & {8{strb_buf2_commit[3]}}), 
                           (read_data_way1[23:16] & {8{~strb_buf2_commit[2]}}) | (wdata_buf2_masked[23:16] & {8{strb_buf2_commit[2]}}), 
                           (read_data_way1[15:8] & {8{~strb_buf2_commit[1]}}) | (wdata_buf2_masked[15:8] & {8{strb_buf2_commit[1]}}), 
                           (read_data_way1[7:0] & {8{~strb_buf2_commit[0]}}) | (wdata_buf2_masked[7:0] & {8{strb_buf2_commit[0]}})}; 
      else rdata_sel_value = read_data_way1;
    end
  end

  //assign rdata_sel_value = hit_infer[0] ? read_data_way0 : read_data_way1;
  logic [1:0] offset_buf3_infer_for_axi_forbid;

  always @(posedge clk) begin
    if (! rstn) offset_buf3_infer_for_axi_forbid <= 1'b0;
    else offset_buf3_infer_for_axi_forbid <= offset_buf2_infer;
  end

  logic [31:0] read_data_way0_for_axi_forbid, read_data_way1_for_axi_forbid;

  always @(*) begin
    case (offset_buf3_infer_for_axi_forbid)
      2'b00: begin
        read_data_way0_for_axi_forbid = read_data_way0_infer[31:0];
        read_data_way1_for_axi_forbid = read_data_way1_infer[31:0];
      end
      2'b01: begin
        read_data_way0_for_axi_forbid = read_data_way0_infer[63:32];
        read_data_way1_for_axi_forbid = read_data_way1_infer[63:32];
      end
      2'b10: begin
        read_data_way0_for_axi_forbid = read_data_way0_infer[95:64];
        read_data_way1_for_axi_forbid = read_data_way1_infer[95:64];
      end
      2'b11: begin
        read_data_way0_for_axi_forbid = read_data_way0_infer[127:96];
        read_data_way1_for_axi_forbid = read_data_way1_infer[127:96];
      end
    endcase
  end

  register # (
    .WIDTH(32+32+128+128+32)
  )
  register_for_read_data_infer (
    .clk(clk),
    .rstn(rstn),
    .we(~miss_infer),
    .din({read_data_way0, read_data_way1, read_data_way0_infer, read_data_way1_infer, rdata_sel_value}),
    .dout({read_data_way0_buf2, read_data_way1_buf2, read_data_way0_buf2_infer, read_data_way1_buf2_infer, rdata_sel_value_buf2})
  );

  logic [31:0] rdata_sel_value_buf2_for_axi_forbid;

  always @(*) begin
    if (miss_commit_buf_for_conflict ^ use_table_data_buf2_infer[0]) rdata_sel_value_buf2_for_axi_forbid = read_data_way0_for_axi_forbid;
    else rdata_sel_value_buf2_for_axi_forbid = read_data_way1_for_axi_forbid;
  end

  // register # (
  //   .WIDTH(128+128)
  // )
  // register_for_read_data_commit (
  //   .clk(clk),
  //   .rstn(rstn),
  //   .we(~miss_commit),
  //   .din({read_data_way0_commit, read_data_way1_commit}),
  //   .dout({read_data_way0_buf2_commit, read_data_way1_buf2_commit})
  // );

  register # (
    .WIDTH(128+128)
  )
  register_for_read_data_commit (
    .clk(clk),
    .rstn(rstn),
    .we(~former_miss_commit),
    .din({read_data_way0_commit, read_data_way1_commit}),
    .dout({read_data_way0_buf2_commit, read_data_way1_buf2_commit})
  );

  register # (
    .WIDTH(2*(30-$clog2(D_CACHE_LINE_NUM)-$clog2(D_CACHE_LINE_SIZE)))
  )
  register_for_tag_infer (
    .clk(clk),
    .rstn(rstn),
    .we(~miss_infer),
    .din({read_tag_way0_infer, read_tag_way1_infer}),
    .dout({read_tag_way0_buf2_infer, read_tag_way1_buf2_infer})
  );

  register # (
    .WIDTH(2*(30-$clog2(D_CACHE_LINE_NUM)-$clog2(D_CACHE_LINE_SIZE)))
  )
  register_for_tag_commit (
    .clk(clk),
    .rstn(rstn),
    .we(~miss_commit),
    .din({read_tag_way0_commit, read_tag_way1_commit}),
    .dout({read_tag_way0_buf2_commit, read_tag_way1_buf2_commit})
  );

  logic [127:0] axi_rdata_buf;

  logic [31:0] axi_rdata_temp;

  always @(*) begin
    case(offset_buf2_infer)
      2'b00: axi_rdata_temp = axi_rdata[31:0];
      2'b01: axi_rdata_temp = axi_rdata[63:32];
      2'b10: axi_rdata_temp = axi_rdata[95:64];
      2'b11: axi_rdata_temp = axi_rdata[127:96];
      default: axi_rdata_temp = 32'b0; // 默认情况，防止
    endcase
  end

  always @(posedge clk) begin
    if (!rstn) axi_rdata_buf <= 128'b0;
    else axi_rdata_buf <= axi_rdata;
  end

  //logic [31:0] rdata_sel_value_buf2_for_axi_forbid;

  assign rdata_temp1 = uncache_buf2_infer ? axi_rdata_buf[31:0] : axi_rdata_temp;
  assign rdata_temp2 = index_sel_infer[0] ? ((axi_forbid_serious & ~uncache_buf2_infer) ? rdata_sel_value_buf2_for_axi_forbid : rdata_temp1) : rdata_sel_value_buf2;

  always @(*) begin
    case (found_infer)
      4'b0000: rdata_temp3 = rdata_temp2; //没有找到
      4'b0001: rdata_temp3 = {rdata_temp2[31:8], store_buffer_found_data[7:0]}; //找到第0个
      4'b0010: rdata_temp3 = {rdata_temp2[31:16], store_buffer_found_data[15:8], rdata_temp2[7:0]}; //找到第1个
      4'b0100: rdata_temp3 = {rdata_temp2[31:24], store_buffer_found_data[23:16], rdata_temp2[15:0]}; //找到第2个
      4'b1000: rdata_temp3 = {store_buffer_found_data[31:24], rdata_temp2[23:0]}; //找到第3个
      4'b0011: rdata_temp3 = {rdata_temp2[31:16], store_buffer_found_data[15:0]};
      4'b1100: rdata_temp3 = {store_buffer_found_data[31:16], rdata_temp2[15:0]};
      4'b0101: rdata_temp3 = {rdata_temp2[31:24], store_buffer_found_data[23:16], rdata_temp2[15:8], rdata_temp2[7:0]};
      4'b1010: rdata_temp3 = {store_buffer_found_data[31:24], rdata_temp2[23:16], store_buffer_found_data[15:8], rdata_temp2[7:0]};
      4'b0110: rdata_temp3 = {rdata_temp2[31:24], store_buffer_found_data[23:16], rdata_temp2[15:0]};
      4'b1001: rdata_temp3 = {store_buffer_found_data[31:24], rdata_temp2[23:8], store_buffer_found_data[7:0]};
      4'b1011: rdata_temp3 = {store_buffer_found_data[31:24], rdata_temp2[23:16], store_buffer_found_data[15:0]};
      4'b1110: rdata_temp3 = {store_buffer_found_data[31:8], rdata_temp2[7:0]};
      4'b1101: rdata_temp3 = {store_buffer_found_data[31:16], rdata_temp2[15:8], store_buffer_found_data[7:0]};
      4'b0111: rdata_temp3 = {rdata_temp2[31:24], store_buffer_found_data[23:0]};
      default: rdata_temp3 = store_buffer_found_data;
    endcase
  end

  always @(*) begin
    if (uncache_buf2_commit) begin
      case (strb_buf2_commit)
        4'b1111: d_wsize = 3'b010;
        4'b1100: d_wsize = 3'b001; // 16-bit store
        4'b0011: d_wsize = 3'b001; // 16
        default: d_wsize = 3'b000; // 8-bit store
      endcase 
    end
    else d_wsize = 3'b010;
  end

  //assign d_wsize = {1'b0, ~uncache_buf2_commit | &strb_buf2_commit, (~strb_buf2_commit[3] & strb_buf2_commit[1] & strb_buf2_commit[0]) | (strb_buf2_commit[3] & strb_buf2_commit[2] & ~strb_buf2_commit[1])}; // 00: 8-bit, 01: 16-bit, 10: 32-bit, 11: 64-bit

  always @(*) begin
    if (load_type_buf2_infer[1]) begin
      rdata = rdata_temp3;
      d_rsize_infer = 3'b010; // 32-bit load
    end
    else if (load_type_buf2_infer[0]) begin
      if (sign_extend_buf2_infer) begin
        if ((~byte_offset_buf2_infer[1])) rdata = {{16{rdata_temp3[15]}}, rdata_temp3[15:0]};
        else rdata = {{16{rdata_temp3[31]}}, rdata_temp3[31:16]};
      end
      else begin
        if ((~byte_offset_buf2_infer[1])) rdata = {16'b0, rdata_temp3[15:0]};
        else rdata = {16'b0, rdata_temp3[31:16]};
      end
      if (uncache_buf2_infer) d_rsize_infer = 3'b001; // 16-bit load
      else d_rsize_infer = 3'b010; // 32-bit load
    end
    else begin
      if (sign_extend_buf2_infer) begin
          case (byte_offset_buf2_infer)
            2'b11: rdata = {{24{rdata_temp3[31]}}, rdata_temp3[31:24]};
            2'b10: rdata = {{24{rdata_temp3[23]}}, rdata_temp3[23:16]};
            2'b01: rdata = {{24{rdata_temp3[15]}}, rdata_temp3[15:8]};
            2'b00: rdata = {{24{rdata_temp3[7]}}, rdata_temp3[7:0]};
          endcase
      end
      else begin
          case (byte_offset_buf2_infer)
            2'b11: rdata = {24'b0, rdata_temp3[31:24]};
            2'b10: rdata = {24'b0, rdata_temp3[23:16]};
            2'b01: rdata = {24'b0, rdata_temp3[15:8]};
            2'b00: rdata = {24'b0, rdata_temp3[7:0]};
          endcase
      end
      if (uncache_buf2_infer) d_rsize_infer = 3'b000;
      else d_rsize_infer = 3'b010; // 32-bit load
    end
  end

  assign store_buffer_lookup_addr = {ptag_buf2_infer, index_buf2_infer, offset_buf2_infer};

  assign enq_addr = {ptag_buf2_infer, index_buf2_infer, offset_buf2_infer, byte_offset_buf2_infer};
  assign enq_valid = valid_buf2_sb & ~exception_ALE_buf2 & ~fake_miss1_infer & ~flush & ~tlb_exception_found_buf2;
  assign enq_data = wdata_buf2_sb;
  assign enq_strb = strb_buf2_sb;
  assign enq_uncache = uncache_buf2_infer;
  assign enq_cacop = cacop_en_buf2_sb;
  assign enq_cacop_code = cacop_code_buf2_sb;
  assign enq_invalid_sc_w = invalid_sc_w_buf2_infer;

  assign d_wstrb_commit = uncache_buf2_commit ? strb_buf2_commit : 4'b1111;

  assign valid_tlb = (valid_buf1_infer | valid_buf1_sb) & ~cacop_en_buf1_sb & ~invalid_sc_w_buf1_infer;

  assign op = valid_buf1_sb;

  // assign d_rlen = {6'b0, {2{~uncache_buf2_infer}}};
  // assign d_wlen = {6'b0, {2{~uncache_buf2_commit}}};

  
endmodule