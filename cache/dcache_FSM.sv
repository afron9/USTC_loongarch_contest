module dcache_FSM(
  input  logic        clk, rstn,
  input  logic        op,//op为0代表读，为1代表写
  input  logic        valid,
  input  logic [31:0] addr,
  input  logic [31:0] write_data,
  input  logic        cacop_en,
  input  logic        uncache,
  input  logic        cacop_finish,
  input  logic        refill_enable,
  input  logic        replace_enable,
  input  logic        hit,
  input  logic        dirty,
  output logic [31:0] read_data,
  output logic        read_willing,
  output logic        write_willing,
  output logic        will_be_idle
);

  localparam IDLE = 2'd0,
             CACOP = 2'd1,
             REPLACE = 2'd2,
             REFILL = 2'd3;
             
  logic [2:0] cs, ns;
  logic uncache_read, uncache_write;

  assign uncache_read = uncache & ~op;
  assign uncache_write = uncache & op;

  assign read_willing = (cs == REFILL);
  assign write_willing = (cs == REPLACE);

  always @(posedge clk) begin
    if (! rstn) begin
      cs <= IDLE;
    end
    else cs <= ns;
  end

  always @(*) begin
    case (cs) 
      IDLE: begin
        will_be_idle = 1'b0;
        if (cacop_en) ns = CACOP;
        else if (! hit) 
          if (dirty) ns = REPLACE;
          else ns = REFILL;
        else ns = IDLE;
      end 
      REPLACE: begin
        if (replace_enable) begin
          if (uncache_write) begin
            ns = IDLE;
            will_be_idle = 1'b1;
          end
          else begin
            ns = REFILL;
            will_be_idle = 1'b0;
          end
        end
        else begin
          ns = REPLACE;
          will_be_idle = 1'b0;
        end
      end
      REFILL: begin
        if (refill_enable) begin
          ns = IDLE;
          will_be_idle = 1'b1;
        end
        else begin
          ns = REFILL;
          will_be_idle = 1'b0;
        end
      end
      CACOP: begin
        if (cacop_finish) begin
          ns = IDLE;
          will_be_idle = 1'b1;
        end
        else begin
            ns = CACOP;
            will_be_idle = 1'b0;
        end
      end
    endcase
  end
endmodule