module data_table #(
  parameter DEPTH = 256,
  parameter WIDTH = 128
) (
  input  logic                        clk, 
  input  logic [1:0]                  infer_write_en,//两位分别对应两路使能
  input  logic [1:0]                  commit_write_en,
  input  logic                        en_infer,
  input  logic                        en_commit,
  input  logic [$clog2(DEPTH)-1:0]    infer_addr,
  input  logic [$clog2(WIDTH/32)-1:0] infer_offset,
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
  logic [WIDTH/8-1:0] we_commit_way0, we_commit_way1;

  logic [WIDTH-1:0] read_data_way0_temp2, read_data_way1_temp2, commit_write_data_temp;

  assign commit_write_data_temp = from_axi ? commit_axi_data : ({{(WIDTH-32){1'b0}}, commit_write_data} << {commit_offset, 3'b000});
;
  assign we_commit = from_axi ? {(WIDTH/8){1'b1}} : ({{(WIDTH/8-4){1'b0}}, commit_strb} << {commit_offset, 2'b00});
  assign we_infer_way0 = {(WIDTH/8){infer_write_en[0]}};
  assign we_infer_way1 = {(WIDTH/8){infer_write_en[1]}};
  assign we_commit_way0 = {(WIDTH/8){commit_write_en[0]}} & we_commit;
  assign we_commit_way1 = {(WIDTH/8){commit_write_en[1]}} & we_commit;

  assign read_data_way0_temp2 = read_data_way0_infer >> {infer_offset, 3'b000};
  assign read_data_way1_temp2 = read_data_way1_infer >> {infer_offset, 3'b000};
  assign read_data_way0 = read_data_way0_temp2[31:0];
  assign read_data_way1 = read_data_way1_temp2[31:0];

  data_bram # (
    .NBCOL(WIDTH/8),
    .COLWIDTH(8),
    .RAMDEPTH(DEPTH)
  )
  data_way0 (
    .addra(infer_addr),
    .addrb(commit_addr),
    .dina(infer_write_data),
    .dinb(commit_write_data_temp),
    .clka(clk),
    .wea(we_infer_way0),
    .web(we_commit_way0),
    .ena(en_infer),
    .enb(en_commit),
    .douta(read_data_way0_infer),
    .doutb(read_data_way0_commit)
  );

  data_bram # (
    .NBCOL(WIDTH/8),
    .COLWIDTH(8),
    .RAMDEPTH(DEPTH)
  )
  data_bram_inst (
    .addra(infer_addr),
    .addrb(commit_addr),
    .dina(infer_write_data),
    .dinb(commit_write_data_temp),
    .clka(clk),
    .wea(we_infer_way1),
    .web(we_commit_way1),
    .ena(en_infer),
    .enb(en_commit),
    .douta(read_data_way1_infer),
    .doutb(read_data_way1_commit)
  );
  
endmodule