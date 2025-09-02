`timescale 1ns / 1ps
module data_table_icache #(
  parameter DEPTH = 256,
  parameter WIDTH = 512
) (
  input  logic                        clk,
  input  logic [3:0]                  write_en,
  input  logic                        en,
  input  logic [$clog2(DEPTH)-1:0]    addr,
  input  logic [$clog2(512/128)-1:0]  offset,
  input  logic [511:0]                write_data,
  output logic [127:0]                read_data_way0,
  output logic [127:0]                read_data_way1,
  output logic [127:0]                read_data_way2,
  output logic [127:0]                read_data_way3
);

  logic [511:0] line_data_way0, line_data_way1, line_data_way2, line_data_way3;

  always @(*) begin
    case (offset)
      2'b11: begin
        read_data_way0 = line_data_way0[511:384];
        read_data_way1 = line_data_way1[511:384];
        read_data_way2 = line_data_way2[511:384];
        read_data_way3 = line_data_way3[511:384];
      end
      2'b10: begin
        read_data_way0 = line_data_way0[383:256];
        read_data_way1 = line_data_way1[383:256];
        read_data_way2 = line_data_way2[383:256];
        read_data_way3 = line_data_way3[383:256];
      end
      2'b01: begin
        read_data_way0 = line_data_way0[255:128];
        read_data_way1 = line_data_way1[255:128];
        read_data_way2 = line_data_way2[255:128];
        read_data_way3 = line_data_way3[255:128]; 
      end
      2'b00: begin
        read_data_way0 = line_data_way0[127:0];
        read_data_way1 = line_data_way1[127:0];
        read_data_way2 = line_data_way2[127:0];
        read_data_way3 = line_data_way3[127:0];
      end
    endcase
  end

  bram_icache # (
    .RAMWIDTH(WIDTH),
    .RAMDEPTH(DEPTH)
  )
  data_bram_way0 (
    .addra(addr),
    .dina(write_data),
    .clka(clk),
    .wea(write_en[0]),
    .ena(en),
    .douta(line_data_way0)
  );

  bram_icache # (
    .RAMWIDTH(WIDTH),
    .RAMDEPTH(DEPTH)
  )
  data_bram_way1 (
    .addra(addr),
    .dina(write_data),
    .clka(clk),
    .wea(write_en[1]),
    .ena(en),
    .douta(line_data_way1)
  );

  bram_icache # (
    .RAMWIDTH(WIDTH),
    .RAMDEPTH(DEPTH)
  )
  data_bram_way2 (
    .addra(addr),
    .dina(write_data),
    .clka(clk),
    .wea(write_en[2]),
    .ena(en),
    .douta(line_data_way2)
  );

  bram_icache # (
    .RAMWIDTH(WIDTH),
    .RAMDEPTH(DEPTH)
  )
  data_bram_way3 (
    .addra(addr),
    .dina(write_data),
    .clka(clk),
    .wea(write_en[3]),
    .ena(en),
    .douta(line_data_way3)
  );

endmodule