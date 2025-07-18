module data_table_dcache #(
  parameter DEPTH = 256,
  parameter WIDTH = 128
) (
  input  logic                        clk, 
  input  logic [1:0]                  infer_write_en,//两位分别对应两路使能
  input  logic [1:0]                  commit_write_en,
  input  logic                        en_infer,
  input  logic                        en_commit,
  input  logic [$clog2(DEPTH)-1:0]    infer_addr,
  input  logic [1:0]                  infer_offset,
  input  logic [WIDTH-1:0]            infer_write_data,
  input  logic [$clog2(DEPTH)-1:0]    commit_addr,
  input  logic [$clog2(WIDTH/32)-1:0] commit_offset,
  input  logic [31:0]                 commit_write_data,
  input  logic [WIDTH-1:0]            commit_axi_data,
  input  logic                        from_axi,
  input  logic [3:0]                  commit_strb,
  output logic [31:0]                 read_data_way0,
  output logic [31:0]                 read_data_way1,
  output logic [127:0]                read_data_way0_infer,
  output logic [127:0]                read_data_way1_infer,
  output logic [127:0]                read_data_way0_commit,
  output logic [127:0]                read_data_way1_commit
);

  logic [WIDTH/8-1:0] we_infer_way0, we_infer_way1;
  logic [WIDTH/8-1:0] we_commit_way0, we_commit_way1, we_commit_temp, we_commit;

  logic [WIDTH-1:0] commit_write_data_temp1, commit_write_data_temp2, commit_write_data_temp3;

  always @(*) begin
    case (commit_strb)
      4'b0010: commit_write_data_temp1 = {16'b0, commit_write_data[7:0], 8'b0};
      4'b0100: commit_write_data_temp1 = {8'b0, commit_write_data[7:0], 16'b0};
      4'b1000: commit_write_data_temp1 = {commit_write_data[7:0], 24'b0};
      4'b1100: commit_write_data_temp1 = {commit_write_data[15:0], 8'b0};
      default: commit_write_data_temp1 = commit_write_data;
    endcase
  end

  always @(*) begin
    case (commit_offset)
      2'b11: begin
        commit_write_data_temp2 = {commit_write_data_temp1, 96'b0};
        we_commit_temp = {commit_strb, {12{1'b0}}};
      end
      2'b10: begin
        commit_write_data_temp2 = {32'b0, commit_write_data_temp1, 64'b0};
        we_commit_temp = {4'b0, commit_strb, {8{1'b0}}};
      end
      2'b01: begin
        commit_write_data_temp2 = {64'b0, commit_write_data_temp1, 32'b0};
        we_commit_temp = {8'b0, commit_strb, {4{1'b0}}};
      end
      2'b00: begin
        commit_write_data_temp2 = {96'b0, commit_write_data_temp1};
        we_commit_temp = {12'b0, commit_strb};
      end
    endcase
  end

  assign commit_write_data_temp3 = from_axi ? commit_axi_data : commit_write_data_temp3;

  assign we_commit = from_axi ? {(WIDTH/8){1'b1}} : we_commit_temp;
  assign we_infer_way0 = {(WIDTH/8){infer_write_en[0]}};
  assign we_infer_way1 = {(WIDTH/8){infer_write_en[1]}};
  assign we_commit_way0 = {(WIDTH/8){commit_write_en[0]}} & we_commit;
  assign we_commit_way1 = {(WIDTH/8){commit_write_en[1]}} & we_commit;

  always @(*) begin
    case (infer_offset)
      2'b11: begin
        read_data_way0 = read_data_way0_infer[127:96];
        read_data_way1 = read_data_way1_infer[127:96];
      end
      2'b10: begin
        read_data_way0 = read_data_way0_infer[95:64];
        read_data_way1 = read_data_way1_infer[95:64];
      end
      2'b01: begin
        read_data_way0 = read_data_way0_infer[63:32];
        read_data_way1 = read_data_way1_infer[63:32];
      end
      2'b00: begin
        read_data_way0 = read_data_way0_infer[31:0];
        read_data_way1 = read_data_way1_infer[31:0];
      end 
    endcase
  end

  data_bram_dcache # (
    .NBCOL(WIDTH/8),
    .COLWIDTH(8),
    .RAMDEPTH(DEPTH)
  )
  data_way0 (
    .addra(infer_addr),
    .addrb(commit_addr),
    .dina(infer_write_data),
    .dinb(commit_write_data_temp2),
    .clka(clk),
    .wea(we_infer_way0),
    .web(we_commit_way0),
    .ena(en_infer),
    .enb(en_commit),
    .douta(read_data_way0_infer),
    .doutb(read_data_way0_commit)
  );

  data_bram_dcache # (
    .NBCOL(WIDTH/8),
    .COLWIDTH(8),
    .RAMDEPTH(DEPTH)
  )
  data_way1 (
    .addra(infer_addr),
    .addrb(commit_addr),
    .dina(infer_write_data),
    .dinb(commit_write_data_temp2),
    .clka(clk),
    .wea(we_infer_way1),
    .web(we_commit_way1),
    .ena(en_infer),
    .enb(en_commit),
    .douta(read_data_way1_infer),
    .doutb(read_data_way1_commit)
  );
  
endmodule