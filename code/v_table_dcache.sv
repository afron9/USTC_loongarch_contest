`timescale 1ns / 1ps
module v_table_dcache #(
  parameter DEPTH = 256
) (
  input  logic                     clk, rstn,
  input  logic [1:0]               write_en_infer,
  input  logic [1:0]               write_en_commit,
  input  logic                     write_data_infer,
  input  logic                     write_data_commit,
  input  logic [$clog2(DEPTH)-1:0] addr_infer,
  input  logic [$clog2(DEPTH)-1:0] addr_commit,
  output logic [1:0]               v_infer,
  output logic [1:0]               v_commit
);

  logic [1:0] regs [DEPTH-1:0];

  //初始化
  always @(posedge clk) begin
    if (! rstn) begin
      for(integer i = 0; i < DEPTH; i = i + 1) begin
        regs[i] <= 2'b00;
      end
    end
    else begin
      if (write_en_infer[0]) regs[addr_infer][0] <= write_data_infer; //同步写
      if (write_en_infer[1]) regs[addr_infer][1] <= write_data_infer; //同步写
      if (write_en_commit[0]) regs[addr_commit][0] <= write_data_commit; //同步写
      if (write_en_commit[1]) regs[addr_commit][1] <= write_data_commit; //同步写
    end
  end

  assign v_infer = regs[addr_infer];
  assign v_commit = regs[addr_commit];
endmodule