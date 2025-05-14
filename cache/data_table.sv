module data_table #(
  parameter DEPTH = 256,
  parameter WIDTH = 128
) (
  input  logic                        clk, rstn,
  input  logic [1:0]                  write_en,//两位分别对应两路使能
  input  logic [$clog2(DEPTH)-1:0]    write_addr,
  input  logic [$clog2(DEPTH)-1:0]    read_addr,
  input  logic [$clog2(WIDTH/32)-1:0] write_offset,
  input  logic [$clog2(WIDTH/32)-1:0] read_offset,
  input  logic [31:0]                 write_data,
  input  logic [3:0]                  strb,
  output logic [31:0]            read_data_way0,
  output logic [31:0]            read_data_way1
);

  logic [WIDTH/8-1:0] wea_way0, wea_way1;
  logic [WIDTH/8-1:0] real_strb;

  logic [WIDTH-1:0] read_data_way0_temp1, read_data_way1_temp1, read_data_way0_temp2, read_data_way1_temp2;

  assign real_strb = ({{(WIDTH-4){1'b0}}, strb} << {write_offset, 2'b00});
  assign wea_way0 = {(WIDTH/8){write_en[0]}} & real_strb;
  assign wea_way1 = {(WIDTH/8){write_en[0]}} & real_strb;

  assign read_data_way0_temp2 = read_data_way0_temp1 >> {read_offset, 3'b000};
  assign read_data_way1_temp2 = read_data_way1_temp1 >> {read_offset, 3'b000};
  assign read_data_way0 = read_data_way0_temp2[31:0];
  assign read_data_way1 = read_data_way1_temp2[31:0];

  data_bram # (
    .NB_COL(WIDTH/8),
    .COL_WIDTH(8),
    .RAM_DEPTH(DEPTH)
  )
  data_way0 (
    .addra(write_addr),
    .addrb(read_addr),
    .dina(write_data),
    .clka(clka),
    .wea(wea_way0),
    .doutb(read_data_way0_temp1)
  );

  data_bram # (
    .NB_COL(WIDTH/8),
    .COL_WIDTH(8),
    .RAM_DEPTH(DEPTH)
  )
  data_way1 (
    .addra(write_addr),
    .addrb(read_addr),
    .dina(write_data),
    .clka(clka),
    .wea(wea_way1),
    .doutb(read_data_way1_temp1)
  );
  
endmodule