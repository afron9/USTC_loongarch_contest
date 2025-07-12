//固定优先级，infer优先于commit

module miss_arbitrate #(
  parameter WIDTH = 128
) (
  input  logic             read_willing_infer,
  input  logic             read_willing_commit,
  input  logic             write_willing_infer,
  input  logic             write_willing_commit,
  input  logic [31:0]      addr_read_infer,
  input  logic [31:0]      addr_read_commit,
  input  logic [31:0]      addr_write_infer,
  input  logic [31:0]      addr_write_commit,
  input  logic             refill_enable,
  input  logic             replace_enable,
  input  logic [WIDTH-1:0] axi_wdata_infer,
  input  logic [WIDTH-1:0] axi_wdata_commit,
  output logic             read_willing,
  output logic             write_willing,
  output logic             refill_enable_infer,
  output logic             refill_enable_commit,
  output logic             replace_enable_infer,
  output logic             replace_enable_commit,
  output logic [WIDTH-1:0] axi_wdata,
  output logic [31:0]      axi_write_addr,
  output logic [31:0]      axi_read_addr
);

assign read_willing = read_willing_infer | read_willing_commit;
assign write_willing = write_willing_infer | write_willing_commit;

assign refill_enable_infer = read_willing_infer & refill_enable;
assign refill_enable_commit = ~read_willing_infer & refill_enable;

assign replace_enable_infer = write_willing_infer & replace_enable;
assign replace_enable_commit = ~write_willing_infer & replace_enable;

assign axi_wdata = read_willing_infer ? axi_wdata_infer : axi_wdata_commit;

assign axi_read_addr = read_willing_infer ? addr_read_infer : addr_read_commit;
assign axi_write_addr = write_willing_infer ? addr_write_infer : addr_write_commit;

endmodule