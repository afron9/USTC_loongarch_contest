`timescale 1ns / 1ps
module icache #(
  parameter I_CACHE_LINE_NUM = 64, //cache行数
  parameter I_CACHE_LINE_SIZE = 4 //cache行大小
) (
  input  logic clk, rstn,
  input  logic valid,
  input  logic [31:0] addr,
  input  logic flush,
  input  logic stall,
  input  logic [511:0] axi_rdata,
  input  logic cacop_en,
  input  logic [1:0] cacop_code,
  input  logic refill_enable,
  input  logic lower_read_willing,
  input  logic uncache,
  input  logic [19:0] ptag_buf1,
  input  logic [1:0] cacop_way,
  input  logic [5:0] cacop_index,
  output logic [31:0] instr1,
  output logic [31:0] instr2,
  output logic [31:0] instr3,
  output logic [31:0] instr4,
  output logic instr_valid,
  output logic read_willing,
  //output logic [31:0] axi_write_addr,
  output logic [31:0] axi_read_addr,
  //output logic [511:0] axi_wdata,
  //output logic exception_ADEF_buf2,
  output logic handling_cacop,
  output logic miss0,
  output logic miss1,
  output logic miss2,
  output logic miss3,
  output logic miss4,
  output logic [7:0] i_rlen,
  output logic [19:0] vtag_buf1
);
//由于一次性给出128位数据，所以会忽略低四位数据

  logic [127:0] instr;
  logic exception_ADEF_buf2;

  assign {instr4, instr3, instr2, instr1} = instr;

  logic [$clog2(I_CACHE_LINE_NUM)-1:0] index, index_buf1, index_buf2, data_index_sel_value, use_index_sel_value, tag_index_sel_value, valid_index_sel_value;
  logic [1:0] offset, offset_buf1, offset_buf2;
  logic [25-$clog2(I_CACHE_LINE_NUM):0] vtag, ptag_buf2;
  logic exception_ADEF, exception_ADEF_buf1;
  logic [127:0] read_data_way0, read_data_way1, read_data_way2, read_data_way3, chosen_read_data, chosen_read_data_buf2, chosen_read_data_buf2_backup, chosen_read_data_buf2_backup_temp;
  //logic [511:0] line_data_way0, line_data_way1, line_data_way2, line_data_way3;
  logic [25-$clog2(I_CACHE_LINE_NUM):0] douta_tag_way0, douta_tag_way1, douta_tag_way2, douta_tag_way3;
  logic [1:0] cacop_code_buf1;
  logic cacop_code0_buf1, cacop_code1_buf1, cacop_code2_buf1;
  logic [1:0] cacop_victim_way, cacop_victim_way_buf1;
  logic valid_buf1, valid_buf2;

  logic miss;
  logic forward_forbid_miss;
  logic stall_buf;

  //logic [1:0] hit_buf;

  always @(posedge clk) begin
    if (! rstn) stall_buf <= 1'b0;
    else if (stall) stall_buf <= 1'b1;
    else stall_buf <= 1'b0;
  end

  assign miss0 = miss;
  assign miss1 = miss;
  assign miss2 = miss;
  assign miss3 = miss;
  assign miss4 = miss;

  logic have_flushed;

  logic [31:0] addr_buf1, addr_buf2;

  assign offset = addr[5:4];
  assign index = addr[$clog2(I_CACHE_LINE_NUM)+5:6];
  assign vtag = addr[31:$clog2(I_CACHE_LINE_NUM)+6];

  assign exception_ADEF = (addr[0] | addr[1]) & ~cacop_en;
  assign cacop_victim_way = cacop_way;

  assign cacop_code0_buf1 = ~(|cacop_code_buf1[1:0]);
  assign cacop_code1_buf1 = cacop_code_buf1[0];
  assign cacop_code2_buf1 = cacop_code_buf1[1];

  logic next_miss, former_miss;
  logic uncache_buf2, cacop_en_buf1, cacop_en_buf2;
  logic clear_miss, bram_enable;
  logic [1:0] index_sel;
  logic [3:0] v;
  logic [3:0] hit, hit_buf2_backup, real_hit;
  logic [2:0] use_info, use_info_buf2;

  logic cacop_operate_only_tag, v_table_write_data;
  logic [2:0] use_table_write_data, use_table_write_en;
  logic [3:0] data_table_write_en, tag_table_write_en, v_table_write_en;
  logic [25-$clog2(I_CACHE_LINE_NUM):0] tag_table_write_data;

  logic [3:0] cacop_victim_way_decoded_buf1;

  always @(*) begin
    case (cacop_victim_way_buf1)
      2'b00: cacop_victim_way_decoded_buf1 = 4'b0001;
      2'b01: cacop_victim_way_decoded_buf1 = 4'b0010;
      2'b10: cacop_victim_way_decoded_buf1 = 4'b0100;
      default: cacop_victim_way_decoded_buf1 = 4'b1000;
    endcase
  end

  assign real_hit = (index_sel[0] | (~stall & stall_buf)) ? hit_buf2_backup : hit;

  always @(posedge clk) begin
    if (! rstn | (~miss)) have_flushed <= 1'b0;
    else if (flush) have_flushed <= 1'b1;
  end

  always @(*) begin
    if (cacop_en_buf1) begin
      if (cacop_code1_buf1) begin
        v_table_write_en = cacop_victim_way_decoded_buf1;
        v_table_write_data = 1'b0;
        valid_index_sel_value = cacop_index_buf1;
      end
      else if (cacop_code2_buf1) begin
        v_table_write_en = real_hit;
        v_table_write_data = 1'b0;
        valid_index_sel_value = cacop_index_buf1;
      end
      else begin
        v_table_write_en = data_table_write_en;
        v_table_write_data = 1'b1;
        valid_index_sel_value = cacop_index_buf1;
      end
    end
    else begin
      v_table_write_en = data_table_write_en;
      v_table_write_data = 1'b1;
      valid_index_sel_value = use_index_sel_value;
    end
  end

  logic [1:0] cacop_tag_table_write_en;

  logic [3:0] use_info_victim_way_buf2;
  logic [2:0] use_table_miss_write_en, use_table_miss_write_data, use_table_hit_write_en, use_table_hit_write_data;

  always @(*) begin
    casex (use_info_buf2)
      3'bx00: begin
        use_info_victim_way_buf2 = 4'b0001;
        use_table_miss_write_data = 3'b011; 
        use_table_miss_write_en = 3'b011;
      end
      3'bx10: begin
        use_info_victim_way_buf2 = 4'b0010;
        use_table_miss_write_data = 3'b001;
        use_table_miss_write_en = 3'b011;
      end
      3'b0x1: begin
        use_info_victim_way_buf2 = 4'b0100;
        use_table_miss_write_data = 3'b100;
        use_table_miss_write_en = 3'b101;
      end
      default: begin
        use_info_victim_way_buf2 = 4'b1000;
        use_table_miss_write_data = 3'b000;
        use_table_miss_write_en = 3'b101;
      end
    endcase
  end

  always @(*) begin
    case (real_hit)
      4'b0001: begin
        use_table_hit_write_data = 3'b011;
        use_table_hit_write_en = 3'b011;
      end
      4'b0010: begin
        use_table_hit_write_data = 3'b001;
        use_table_hit_write_en = 3'b011;
      end
      4'b0100: begin
        use_table_hit_write_data = 3'b100;
        use_table_hit_write_en = 3'b101;
      end
      default: begin
        use_table_hit_write_data = 3'b000;
        use_table_hit_write_en = 3'b101;
      end 
    endcase
  end

  assign cacop_operate_only_tag = cacop_en_buf1 & cacop_code0_buf1 & valid_buf1;
  assign data_table_write_en = {4{index_sel[1] & ~uncache_buf2 & ~have_flushed}} & use_info_victim_way_buf2;
  assign tag_table_write_en = index_sel[1] ? data_table_write_en : cacop_victim_way_decoded_buf1 & {4{cacop_operate_only_tag}};
  assign use_table_write_en = index_sel[1] ? use_table_miss_write_en & {3{~uncache_buf2 & ~have_flushed & ~flush}} : real_hit & {3{~uncache & ~flush}};
  assign use_table_write_data = index_sel[1] ? use_table_miss_write_data : use_table_hit_write_data;
  assign data_index_sel_value = index_sel[1] ? index_buf2 : index;
  assign use_index_sel_value = index_sel[1] ? index_buf2 : index_buf1;
  assign tag_index_sel_value = cacop_operate_only_tag ? cacop_index_buf1 : (cacop_en ? cacop_index : data_index_sel_value);
  assign tag_table_write_data = cacop_operate_only_tag ? {(26-$clog2(I_CACHE_LINE_NUM)){1'b0}} : ptag_buf2;

  logic forward_enable;
  logic [5:0] cacop_index_buf1;

  assign handling_cacop = cacop_en | cacop_en_buf1;

  assign next_miss = ((~(|real_hit)) | uncache) & valid_buf1 & ~exception_ADEF_buf1 & ~flush & ~forward_forbid_miss & ~cacop_en_buf1;

  always @(posedge clk) begin
    if (! rstn) miss <= 1'b0;
    else if (miss) miss <= ~clear_miss;
    else miss <= next_miss & ~stall;

    if (! rstn) former_miss <= 1'b0;
    // else if (former_miss) former_miss <= ~clear_miss;
    else former_miss <= miss | stall;
  end

  register #(
    .WIDTH(26+1+1+2+2+1+2+32+6)
  ) 
  register_1 (
    .clk(clk),
    .rstn(rstn & ~flush),
    .we(~miss & ~stall),
    .din({vtag, index, exception_ADEF, cacop_victim_way, cacop_en, cacop_code, offset, valid, addr, cacop_index}),
    .dout({vtag_buf1, index_buf1, exception_ADEF_buf1, cacop_victim_way_buf1, cacop_en_buf1, cacop_code_buf1, offset_buf1, valid_buf1, addr_buf1, cacop_index_buf1})
  );

  register #(
    .WIDTH(26+1+128+3+2+1+1+1+32)
  )
  register_2 (
    .clk(clk),
    .rstn(rstn & (~flush | miss)),
    .we(~miss & ~stall),
    .din({ptag_buf1, index_buf1, exception_ADEF_buf1, (index_sel[0] | (~stall & stall_buf)) ? chosen_read_data_buf2_backup : chosen_read_data, use_info, offset_buf1, valid_buf1, uncache, cacop_en_buf1, addr_buf1}),
    .dout({ptag_buf2, index_buf2, exception_ADEF_buf2, chosen_read_data_buf2, use_info_buf2, offset_buf2, valid_buf2, uncache_buf2, cacop_en_buf2, addr_buf2})
  );

  register #(
    .WIDTH(4+128)
  )
  register_3 (
    .clk(clk),
    .rstn(rstn & ~flush),
    .we(~former_miss & (stall | miss)),
    .din({real_hit, chosen_read_data}),
    .dout({hit_buf2_backup, chosen_read_data_buf2_backup_temp})
  );

  assign chosen_read_data_buf2_backup = chosen_read_data_buf2_backup_temp;

  icache_FSM  icache_FSM_inst (
    .clk(clk),
    .rstn(rstn),
    .refill_enable(refill_enable),
    .miss(miss),
    .uncache(uncache_buf2 & valid_buf2 & ~cacop_en_buf2 & ~stall),
    .read_willing(read_willing),
    .lower_read_willing(lower_read_willing),
    .clear_miss(clear_miss),
    .index_sel(index_sel),
    .bram_enable(bram_enable)
  );

  data_table_icache # (
    .DEPTH(I_CACHE_LINE_NUM),
    .WIDTH(512)
  )
  data_table_cache_inst (
    .clk(clk),
    .write_en(data_table_write_en),
    .en(bram_enable),
    .addr(data_index_sel_value),
    .offset(offset_buf1),
    .write_data(axi_rdata),
    .read_data_way0(read_data_way0),
    .read_data_way1(read_data_way1),
    .read_data_way2(read_data_way2),
    .read_data_way3(read_data_way3)
  );

  tag_table_icache # (
    .WIDTH(26-$clog2(I_CACHE_LINE_NUM)),
    .DEPTH(I_CACHE_LINE_NUM)
  )
  tag_table_icache_inst (
    .clk(clk),
    .write_en(tag_table_write_en),
    .en(bram_enable),
    .addr(tag_index_sel_value),
    .write_data(tag_table_write_data),
    .douta_tag_way0(douta_tag_way0),
    .douta_tag_way1(douta_tag_way1),
    .douta_tag_way2(douta_tag_way2),
    .douta_tag_way3(douta_tag_way3)
  );

  v_table_icache # (
    .DEPTH(I_CACHE_LINE_NUM)
  )
  v_table_icache_inst (
    .clk(clk),
    .rstn(rstn),
    .write_en(v_table_write_en),
    .write_data(v_table_write_data),
    .addr(valid_index_sel_value),
    .v(v)
  );

  use_table_icache # (
    .DEPTH(I_CACHE_LINE_NUM)
  )
  use_table_icache_inst (
    .clk(clk),
    .rstn(rstn),
    .write_en(use_table_write_en),
    .write_data(use_table_write_data),
    .addr(use_index_sel_value),
    .use_info(use_info)
  );

  assign hit[0] = v[0] && (douta_tag_way0 == ptag_buf1);
  assign hit[1] = v[1] && (douta_tag_way1 == ptag_buf1);
  assign hit[2] = v[2] && (douta_tag_way2 == ptag_buf1);
  assign hit[3] = v[3] && (douta_tag_way3 == ptag_buf1);

  assign chosen_read_data = {128{hit[0]}} & read_data_way0 |
                             {128{hit[1]}} & read_data_way1 |
                             {128{hit[2]}} & read_data_way2 |
                             {128{hit[3]}} & read_data_way3;

  logic [127:0] instr_temp, instr_temp_backup;
  logic [511:0] axi_rdata_buf;

  always @(posedge clk) begin
    if (! rstn) axi_rdata_buf <= 512'b0;
    else if (clear_miss) axi_rdata_buf <= axi_rdata;
  end

  always @(*) begin
    case(offset_buf2)
      2'b00: instr_temp = axi_rdata_buf[127:0];
      2'b01: instr_temp = axi_rdata_buf[255:128];
      2'b10: instr_temp = axi_rdata_buf[383:256];
      2'b11: instr_temp = axi_rdata_buf[511:384];
    endcase
  end

  always @(*) begin
    case (offset_buf1)
      2'b00: instr_temp_backup = axi_rdata_buf[127:0];
      2'b01: instr_temp_backup = axi_rdata_buf[255:128];
      2'b10: instr_temp_backup = axi_rdata_buf[383:256];
      2'b11: instr_temp_backup = axi_rdata_buf[511:384];
    endcase
  end

  logic [127:0] instr_temp_backup_for_stall;
  logic have_stalled;

  logic from_axi_temp, from_axi;

  always @(posedge clk) begin
    if (! rstn) from_axi_temp <= 1'b0;
    else if (stall) begin
      if (index_sel[0]) from_axi_temp <= 1'b1;
      else from_axi_temp <= from_axi_temp;
    end
    else from_axi_temp <= 1'b0;
  end

  assign from_axi = from_axi_temp | (index_sel[0]);

  always @(posedge clk) begin
    if (! rstn) instr_temp_backup_for_stall <= 128'b0;
    else if (index_sel[0]) instr_temp_backup_for_stall <= instr_temp_backup;
    // if (! rstn) have_stalled <= 1'b0;
    // else if (stall) begin
    //   if (index_sel[0]) have_stalled <= 1'b1;
    //   else have_stalled <= have_stalled;
    // end
    // else have_stalled <= 1'b0;
  end

  assign instr = from_axi ? instr_temp : ((forward_enable) ? instr_temp_backup_for_stall : chosen_read_data_buf2);

  assign axi_read_addr = {ptag_buf2, index_buf2, 6'b0};

  always @(posedge clk) begin
    if (! rstn) forward_enable <= 1'b0;
    else if (valid_buf2 & index_sel[0]) forward_enable <= (ptag_buf1 == ptag_buf2) && (index_buf1 == index_buf2) && ~uncache;
    else if (((~from_axi & stall_buf) | ~stall_buf) & ~stall) forward_enable <= 1'b0;
  end

  always @(posedge clk) begin
    if (! rstn) forward_forbid_miss <= 1'b0;
    else if (valid_buf2 & index_sel[1]) forward_forbid_miss <= (ptag_buf1 == ptag_buf2) && (index_buf1 == index_buf2) && ~uncache;
    else if (stall) forward_forbid_miss <= forward_forbid_miss;
    else forward_forbid_miss <= 1'b0;
  end

  assign instr_valid = valid_buf2 & ~miss & ~have_flushed & ~stall;

  assign i_rlen = 8'd15;

endmodule