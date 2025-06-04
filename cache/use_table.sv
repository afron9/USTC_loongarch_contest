module use_table #(
  parameter DEPTH = 256
) (
  input  logic                     clk, rstn,
  input  logic [1:0]               infer_write_en,//两位分别对应两路使能
  input  logic [1:0]               commit_write_en,
  input  logic [$clog2(DEPTH)-1:0] infer_write_addr,
  input  logic [$clog2(DEPTH)-1:0] infer_read_addr,
  input  logic [$clog2(DEPTH)-1:0] commit_write_addr,
  input  logic [$clog2(DEPTH)-1:0] commit_read_addr,
  output logic                     infer_way0_use, //read_data默认读出way0的use位
  output logic                     commit_way0_use //commit_data默认读出way0的use位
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
  
  //读优先
  assign infer_way0_use = regs[infer_read_addr][0];
  assign commit_way0_use = regs[commit_read_addr][0];

  always @(posedge clk) begin
    regs[infer_write_addr][0] <= infer_write_en[0];
    regs[infer_write_addr][1] <= infer_write_en[1];
    regs[commit_write_addr][0] <= commit_write_en[0];
    regs[commit_write_addr][1] <= commit_write_en[1];
  end
    
endmodule