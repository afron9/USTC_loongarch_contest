`timescale 1ns / 1ps
//固定优先级，infer优先于commit

module miss_arbitrate #(
  parameter WIDTH = 128
) (
  input  logic             clk, rstn,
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
  input  logic             lower_read_willing,
  input  logic             lower_write_willing,
  input  logic             uncache_buf2_infer,
  input  logic             uncache_buf2_commit,
  input  logic [2:0]       d_rsize_infer,
  input  logic [3:0]       d_wstrb_commit,
  output logic             read_willing,
  output logic             write_willing,
  output logic             refill_enable_infer,
  output logic             refill_enable_commit,
  output logic             replace_enable_infer,
  output logic             replace_enable_commit,
  output logic [WIDTH-1:0] axi_wdata,
  output logic [31:0]      axi_write_addr,
  output logic [31:0]      axi_read_addr,
  output logic             lower_read_willing_infer,
  output logic             lower_read_willing_commit,
  output logic             lower_write_willing_infer,
  output logic             lower_write_willing_commit,
  output logic [7:0]       d_rlen,
  output logic [7:0]       d_wlen,
  output logic [2:0]       d_rsize,
  output logic [3:0]       d_wstrb
);

localparam READ_IDLE = 2'b00,
           READ_INFER = 2'b01,
           READ_COMMIT = 2'b10;

localparam WRITE_IDLE = 2'b00,
           WRITE_INFER = 2'b01,
           WRITE_COMMIT = 2'b10;

logic [1:0] read_cs, read_ns;
logic [1:0] write_cs, write_ns;

always @(posedge clk) begin
  if (!rstn) read_cs <= READ_IDLE;
  else read_cs <= read_ns;

  if (!rstn) write_cs <= WRITE_IDLE;
  else write_cs <= write_ns;
end

assign read_willing = (read_cs == READ_INFER) ? read_willing_infer : read_willing_commit;
assign write_willing = (write_cs == WRITE_INFER) ? write_willing_infer : write_willing_commit;

assign refill_enable_infer = (read_cs == READ_INFER) && refill_enable;
assign refill_enable_commit = (read_cs == READ_COMMIT) && refill_enable;

assign replace_enable_infer = (write_cs == WRITE_INFER) && replace_enable;
assign replace_enable_commit = (write_cs == WRITE_COMMIT) && replace_enable;

assign axi_wdata = (write_cs == WRITE_INFER) ? axi_wdata_infer : axi_wdata_commit;

assign axi_read_addr = (read_ns == READ_INFER || read_cs == READ_INFER) ? addr_read_infer : addr_read_commit;
assign axi_write_addr = (write_ns == WRITE_INFER || write_cs == WRITE_INFER) ? addr_write_infer : addr_write_commit;

assign lower_read_willing_infer = (read_cs == READ_INFER) && lower_read_willing;
assign lower_read_willing_commit = (read_cs == READ_COMMIT) && lower_read_willing;
assign lower_write_willing_infer = (write_cs == WRITE_INFER) && lower_write_willing;
assign lower_write_willing_commit = (write_cs == WRITE_COMMIT) && lower_write_willing;

assign d_rlen = (read_cs == READ_INFER) ? {6'b0, {2{~uncache_buf2_infer}}} : 8'h03;
assign d_wlen = (write_cs == WRITE_INFER) ? 8'h03 : {6'b0, {2{~uncache_buf2_commit}}};

assign d_rsize = (read_cs == READ_INFER) ? d_rsize_infer : 3'b010; // default to 4 bytes
assign d_wstrb = (write_cs == WRITE_INFER) ? 4'b1111 : d_wstrb_commit; // default to full write

always @(*) begin
  case (read_cs)
    READ_IDLE: begin
      if (read_willing_infer) read_ns = READ_INFER;
      else if (read_willing_commit) read_ns = READ_COMMIT;
      else read_ns = READ_IDLE;
    end
    READ_INFER: begin
      if (refill_enable) begin
        if (read_willing_commit) read_ns = READ_COMMIT;
        else read_ns = READ_IDLE;
      end
      else read_ns = READ_INFER;
    end
    default: begin //READ_COMMIT
      if (refill_enable) begin
        if (read_willing_infer) read_ns = READ_INFER;
        else read_ns = READ_IDLE;
      end
      else read_ns = READ_COMMIT;
    end
  endcase
end

always @(*) begin
  case (write_cs)
    WRITE_IDLE: begin
      if (write_willing_infer) write_ns = WRITE_INFER;
      else if (write_willing_commit) write_ns = WRITE_COMMIT;
      else write_ns = WRITE_IDLE;
    end
    WRITE_INFER: begin
      if (replace_enable) begin
        if (write_willing_commit) write_ns = WRITE_COMMIT;
        else write_ns = WRITE_IDLE;
      end
      else write_ns = WRITE_INFER;
    end
    default: begin //WRITE_COMMIT
      if (replace_enable) begin
        if (write_willing_infer) write_ns = WRITE_INFER;
        else write_ns = WRITE_IDLE;
      end
      else write_ns = WRITE_COMMIT;
    end
  endcase
end

endmodule