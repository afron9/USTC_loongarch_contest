module dcache_FSM_for_infer(
  input  logic        clk, rstn,
  input  logic        valid,
  input  logic        uncache,
  input  logic        refill_enable,
  input  logic        replace_enable,
  input  logic        miss,
  input  logic        dirty,
  output logic        read_willing,
  output logic        write_willing,
  output logic        clear_miss,
  output logic [2:0]  index_sel,
  output logic        reserved_time,
  output logic        bram_enable
);

  localparam IDLE = 3'd0,
             REPLACE = 3'd1,
             REFILL = 3'd2,
             CLEAR_MISS = 3'd3,
             HANDLE_INDEX_S2 = 3'd4;

  logic [2:0] cs, ns;

  assign read_willing = (cs == REFILL);
  assign write_willing = (cs == REPLACE);
  assign clear_miss = read_willing & refill_enable;
  assign reserved_time = (cs == HANDLE_INDEX_S2);
  assign index_sel[0] = ~(reserved_time | index_sel[2]);
  assign index_sel[1] = reserved_time;
  assign index_sel[2] = (cs == CLEAR_MISS);
  assign bram_enable = ~((read_willing & ~refill_enable) | (write_willing & ~replace_enable));


  always @(posedge clk) begin
    if (! rstn) begin
      cs <= IDLE;
    end
    else cs <= ns;
  end

  always @(*) begin
    case (cs) 
      IDLE: begin
        if (uncache) ns = REFILL;
        else if (miss & valid) 
          if (dirty) ns = REPLACE;
          else ns = REFILL;
        else ns = IDLE;
      end 
      REPLACE: begin
        if (replace_enable) ns = REFILL;
        else ns = REPLACE;
      end
      REFILL: begin
        if (refill_enable) ns = CLEAR_MISS;
        else ns = REFILL;
      end
      CLEAR_MISS: ns = HANDLE_INDEX_S2;
      HANDLE_INDEX_S2: begin
        if (uncache) ns = REFILL;
        else if (miss & valid)
          if (dirty) ns = REPLACE;
          else ns = REFILL;
        else ns = IDLE;
      end
    endcase
  end
endmodule