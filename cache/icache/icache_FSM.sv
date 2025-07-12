module icache_FSM (
  input  logic       clk, rstn,
  input  logic       refill_enable,
  input  logic       miss,
  input  logic       uncache,
  output logic       read_willing,
  output logic       clear_miss,
  output logic [1:0] index_sel,
  output logic       bram_enable
);

  localparam IDLE = 2'd0,
             REFILL = 2'd1,
             CLEAR_MISS = 2'd2;

  logic [1:0] cs, ns;

  assign read_willing = (cs == REFILL);
  assign clear_miss = (read_willing & refill_enable);
  assign index_sel[0] = (cs == CLEAR_MISS);
  assign index_sel[1] = clear_miss;
  assign bram_enable = ~((read_willing & ~refill_enable));

  always @(posedge clk) begin
    if (! rstn) begin
      cs <= IDLE;
    end
    else cs <= ns;
  end

  always @(*) begin
    case (cs)
      IDLE: begin
        if (miss) ns = REFILL;
        else ns = IDLE;
      end
      REFILL: begin
        if (refill_enable) ns = CLEAR_MISS;
        else ns = REFILL;
      end
      CLEAR_MISS: ns = IDLE;
      default: ns = IDLE;
    endcase
  end
  
endmodule