`define D_CACHE_LINE_NUM 256
`define D_CACHE_LINE_SIZE 4

module dcache (
  input  logic clk, rstn,
  input  logic valid,//一次请求valid只能维持一个周期！（否则按照目前代码逻辑无法处理假hit）
  input  logic op,//操作类型，0表示读，1表示写
  input  logic [30-$clog2(`D_CACHE_LINE_NUM)-$clog2(`D_CACHE_LINE_SIZE):0] tag,
  input  logic [$clog2(`D_CACHE_LINE_NUM)-1:0] index,
  input  logic [$clog2(`D_CACHE_LINE_SIZE)-1:0] offset,
  input  logic [3:0] strb, //字节使能信号
  input  logic [31:0] wdata,
  input  logic cacop_en,
  input  logic uncache,
  input  logic refill_enable,
  input  logic replace_enable,
  input  logic [`D_CACHE_LINE_SIZE*32-1:0] axi_rdata,//我希望转接桥能直接将数据组装好给我
  input  logic axi_rdata_valid,
  input  logic flush,
  input  logic stall,
  output logic [31:0] rdata,
  output logic [`D_CACHE_LINE_SIZE*32-1:0] axi_wdata,//我希望转接桥能自己拆分数据
  output logic [31:0] axi_write_addr,
  output logic [31:0] axi_read_addr,
  output logic rdata_valid,
  output logic read_willing,
  output logic write_willing,
  output logic miss //一定要注意cache miss的时序，不能让它从状态机的组合逻辑出来
);

  logic [$clog2(`D_CACHE_LINE_NUM)-1:0] index;
  logic [$clog2(`D_CACHE_LINE_SIZE)-1:0] offset;
  logic [31-$clog2(`D_CACHE_LINE_NUM)-$clog2(`D_CACHE_LINE_SIZE):0] tag;

  //请求信息缓存
  logic op_buf1, op_buf2, uncache_buf1, uncache_buf2;
  logic [$clog2(`D_CACHE_LINE_NUM)-1:0] index_buf1, index_buf2;
  logic [$clog2(`D_CACHE_LINE_SIZE)-1:0] offset_buf1, offset_buf2;
  logic [31-$clog2(`D_CACHE_LINE_NUM)-$clog2(`D_CACHE_LINE_SIZE):0] tag_buf1, tag_buf2;
  logic [3:0] strb_buf1, strb_buf2;
  logic [31:0] wdata_buf1, wdata_buf2;

  //tagV表信号
  logic [1:0] tagV_hit, tagV_hit_buf;
  logic tagV_write_en, tagV_valid;
  logic [$clog2(`D_CACHE_LINE_NUM)-1:0] tagV_write_addr;
  logic [32-$clog2(`D_CACHE_LINE_NUM)-$clog2(`D_CACHE_LINE_SIZE):0] write_tagV;
  logic [31-$clog2(`D_CACHE_LINE_NUM)-$clog2(`D_CACHE_LINE_SIZE):0] output_tag;

  //data表信号
  logic [1:0] data_table_write_en;
  logic [31:0] data_table_write_data;

  //use表信号
  logic way0_use;
  logic [1:0] direct_write_en;
  logic [1:0] use_table_write_en;

  //脏位表信号
  logic [1:0] dirty_table_write_en;
  logic dirty_table_write_data;
  logic dirty, dirty_buf;

  logic clear_miss;
  logic request_buffer_we;
  //用于将上个周期收到的请求保存一个阶段，以便确认现在的hit为0是否真的没hit
  logic request_buffer_we_buf;

  logic [`D_CACHE_LINE_SIZE*32-1:0] read_data_temp, read_data_temp_buf;

  //独热码，从第0位到第2位代表选择index、index_buf1、index_buf2
  logic [2:0] index_sel;

  logic [$clog2(`D_CACHE_LINE_NUM)-1:0] now_index, now_index1, now_index2, now_index3;

  logic former_miss, former_former_miss;

  //处理完请求之前，请求缓冲池的数据不允许变化
  assign request_buffer_we = valid & ~miss; 

  assign hit = |tagV_hit;

  assign axi_write_addr = {output_tag, index_buf1, {clog2(`D_CACHE_LINE_SIZE){1'b0}}};

  assign axi_read_addr = {tag_buf1, index_buf1, {clog2(`D_CACHE_LINE_SIZE){1'b0}}};

  //时序：发现miss，在下一个周期传出miss信号，此时状态机变为REFILL/REPALCE，给转接桥发送读/写地址
  //miss信号用来阻塞CPU，当cache处理完目前的请求才会拉低miss
  always @(posedge clk) begin
    rdata_valid <= 1'b0;

    request_buffer_we_buf <= request_buffer_we;

    //miss逻辑
    if (! rstn) miss <= 1'b0;
    else if (miss) begin
      if (clear_miss) miss <= 1'b0;
      else miss <= 1'b1;
    end
    else miss <= ~hit & request_buffer_we_buf;

    if (request_buffer_we_buf & hit) begin
      rdata_valid <= 1'b1;
      rdata <= read_data_temp;
    end
    else rdata_valid <= 1'b0;
    if (axi_rdata_valid) begin
      rdata_valid <= 1'b1;
      rdata <= axi_rdata_temp[31:0];
    end
  end

  assign axi_rdata_temp = axi_rdata >> {offset_buf1, 5'b00000};

  dcache_FSM  dcache_FSM_inst (
    .clk(clk),
    .rstn(rstn),
    .op(op),
    .valid(request_buffer_we_buf),
    .cacop_en(cacop_en),
    .uncache(uncache),
    .cacop_finish(cacop_finish),
    .refill_enable(refill_enable),
    .replace_enable(replace_enable),
    .hit(hit),
    .dirty(dirty),
    .read_willing(read_willing),
    .write_willing(write_willing),
    .clear_miss(clear_miss),
    .index_sel(index_sel)
  );

  //缓存CPU发来的请求信息
  register # (
    .WIDTH(1+32+32+4+1)
  )
  request_buffer_1 (
    .clk(clk),
    .rstn(rstn),
    .we(~miss),
    .din({op, index, offset, tag, wdata, strb, uncache}),
    .dout({op_buf1, index_buf1, offset_buf1, tag_buf1, wdata_buf1, strb_buf1, uncache_buf1})
  );

  //这里记录上上个周期的请求信息，为了得到miss时需要写入cache的地址
  register # (
    .WIDTH(1+32+32+4+1)
  )
  request_buffer_2 (
    .clk(clk),
    .rstn(rstn),
    .we(~miss),
    .din({op_buf1, index_buf1, offset_buf1, tag_buf1, wdata_buf1, strb_buf1, uncache_buf1}),
    .dout({op_buf2, index_buf2, offset_buf2, tag_buf2, wdata_buf2, strb_buf2, uncache_buf2})
  );

  register # (
    .WIDTH(2+32+1)
  )
  stage_2_3_buffer (
    .clk(clk),
    .rstn(rstn),
    .we(~miss),
    .din({tagV_hit, read_data_temp, dirty}),
    .dout({tagV_hit_buf, read_data_temp_buf, dirty_buf})
  );

  assign dirty_table_write_en = ({2{op_buf1}} & direct_write_en) | {2{axi_rdata_valid}} & ~uncache_buf1;
  assign dirty_table_write_data = (hit & request_buffer_we_buf) ? 1'b1 : 1'b0;

  //脏位表
  dirty_table # (
    .DEPTH(`D_CACHE_LINE_NUM)
  )
  dirty_table (
    .clk(clk),
    .rstn(rstn),
    .write_en(dirty_table_write_en),
    .read_en(way0_use),
    .write_addr(index_buf1),
    .read_addr(index_buf1),
    .write_data(dirty_table_write_data),
    .read_data(dirty)
  );

  assign direct_write_en = tagV_hit & {2{request_buffer_we_buf}};
  assign use_table_write_en = (direct_write_en | ({2{axi_rdata_valid}} & {way0_use, ~way0_use})) & ~uncache_buf1;
  //当axi_rdata_valid为1时，这时转接桥会同时发来数据，此时需要将use位反转

  //使用位表
  use_table # (
    .DEPTH(`D_CACHE_LINE_NUM)
  )
  use_table (
    .clk(clk),
    .rstn(rstn),
    .write_en(use_table_write_en),
    .write_addr(index_buf1),
    .read_addr(index_buf1),
    .way0_use(way0_use)
  );

  assign tagV_write_en = ({2{axi_rdata_valid}} & {way0_use, ~way0_use}) & ~uncache_buf1;
  assign write_tagV = {tag_buf1, 1'b1};

  assign now_index1 = index_sel[0] ? index : {($clog2(`D_CACHE_LINE_NUM)-1){0}};
  assign now_index2 = index_sel[1] ? index_buf1 : {($clog2(`D_CACHE_LINE_NUM)-1){0}};
  assign now_index3 = index_sel[2] ? index_buf2 : {($clog2(`D_CACHE_LINE_NUM)-1){0}};
  assign now_index = now_index1 | now_index2 | now_index3;

  tagV_table # (
    .WIDTH(33-$clog2(`D_CACHE_LINE_NUM)-$clog2(`D_CACHE_LINE_SIZE)),
    .DEPTH(D_CACHE_LINE_NUM)
  )
  tagV_table_inst (
    .clk(clk),
    .index(now_index),
    .read_tag(tag_buf1),
    .write_addr(tagV_write_index),
    .write_tagV(write_tagV),
    .write_en(tagV_write_en),
    .output_tag(output_tag),
    .hit(tagV_hit)
  );

  assign infer_addr = ({$clog2(`D_CACHE_LINE_NUM){index_sel[0]}} & index) | ({$clog2(`D_CACHE_LINE_NUM){index_sel[1]}} & index_buf1) | ({$clog2(`D_CACHE_LINE_NUM){index_sel[2]}} & index_buf2);
  

  assign read_data_temp = tagV_hit[0] ? read_data_way0 : read_data_way1;
  //uncache情况下不允许写入任何表
  assign data_table_write_en = (({2{op_buf1}} & direct_write_en) | ({2{axi_rdata_valid}} & {~way0_use, way0_use})) & {2{~uncache_buf1}};

  data_table # (
    .DEPTH(DEPTH),
    .WIDTH(32*`D_CACHE_LINE_SIZE)
  )
  data_table_inst (
    .clk(clk),
    .rstn(rstn),
    .infer_write_en(infer_write_en),
    .commit_write_en(commit_write_en),
    .en_infer(en_infer),
    .en_commit(en_commit),
    .infer_addr(infer_addr),
    .infer_offset(infer_offset),
    .infer_write_data(axi_rdata),
    .infer_strb(infer_strb),
    .commit_addr(commit_addr),
    .commit_offset(commit_offset),
    .commit_write_data(commit_write_data),
    .commit_strb(commit_strb),
    .read_data_way0(read_data_way0),
    .read_data_way1(read_data_way1)
  );

  assign axi_wdata = uncache_buf1 ? wdata_buf1 : (way0_use ? read_data_way1 : read_data_way0);

endmodule