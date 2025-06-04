module dirty_table #(
  parameter DEPTH = 256
) (
  input  logic                     clk, rstn,
  input  logic [1:0]               infer_write_en,//两位分别对应两路使能
  input  logic                     infer_read_en,//是0则读第0路，是1则读第1路
  input  logic [1:0]               commit_write_en,
  input  logic [1:0]               commit_read_en,
  input  logic [$clog2(DEPTH)-1:0] infer_write_addr,
  input  logic [$clog2(DEPTH)-1:0] infer_read_addr,
  input  logic [$clog2(DEPTH)-1:0] commit_write_addr,
  input  logic [$clog2(DEPTH)-1:0] commit_read_addr,
  input  logic                     infer_write_data,
  input  logic                     commit_write_data,
  output logic                     infer_read_data,
  output logic                     commit_read_data
);
//同步读，异步写
  logic [1:0] regs [DEPTH-1:0];

  //初始化
  integer i;
  initial begin
    for(i = 0; i < DEPTH; i = i + 1) begin
        regs[i] = 2'b00;
    end
  end
  
  always @(*) begin
    if (infer_read_en) infer_read_data = regs[infer_read_addr][0];
    else infer_read_data = regs[infer_read_addr][1];

    if (commit_read_en) commit_read_data = regs[commit_read_addr][0];
    else commit_read_data = regs[commit_read_addr][1];
  end

  always @(posedge clk) begin
    case (infer_write_en)
      2'b01: regs[infer_write_addr][0] <= infer_write_data;
      2'b10: regs[infer_write_addr][1] <= infer_write_data;
      default: regs[infer_write_addr] <= regs[infer_write_addr];
    endcase

    case (commit_write_en)
      2'b01: regs[commit_write_addr][0] <= commit_write_data;
      2'b10: regs[commit_write_addr][1] <= commit_write_data;
      default: regs[commit_write_addr] <= regs[commit_write_addr];
    endcase
  end
    
endmodule