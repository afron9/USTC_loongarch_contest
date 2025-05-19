module use_table #(
  parameter DEPTH = 256
) (
  input  logic       clk, rstn,
  input  logic [1:0] write_en,//两位分别对应两路使能
  input  logic [$clog2(DEPTH)-1:0] write_addr,
  input  logic [$clog2(DEPTH)-1:0] read_addr,
  output logic       way0_use //read_data默认读出way0的use位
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
  assign way0_use = regs[read_addr][0];

  always @(posedge clk) begin
    case (write_en)
      2'b01: begin
        regs[write_addr][0] <= 1'b1;
        regs[write_addr][1] <= 1'b0;
      end
      2'b10: begin
        regs[write_addr][1] <= 1'b1;
        regs[write_addr][0] <= 1'b0;
      end
      default: regs[write_addr] <= regs[write_addr];
    endcase
  end
    
endmodule