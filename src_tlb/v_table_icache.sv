`timescale 1ns / 1ps
module v_table_icache #(
  parameter DEPTH = 256
) (
  input  logic                     clk, rstn,
  input  logic [3:0]               write_en,
  input  logic                     write_data,
  input  logic [$clog2(DEPTH)-1:0] addr,
  output logic [3:0]               v
);

  logic [3:0] regs [DEPTH-1:0];

  //初始化
  always @(posedge clk) begin
    if (! rstn) begin
      for(int i = 0; i < DEPTH; i = i + 1) begin
        regs[i] <= 4'b0000;
      end
    end
    else begin
      if (write_en[0]) regs[addr][0] <= write_data; //同步写
      if (write_en[1]) regs[addr][1] <= write_data; //同步写
      if (write_en[2]) regs[addr][2] <= write_data; //同步写
      if (write_en[3]) regs[addr][3] <= write_data; //同步写
    end
  end

  assign v = regs[addr];
endmodule