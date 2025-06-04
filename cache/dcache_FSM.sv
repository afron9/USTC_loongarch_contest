module dcache_FSM(
  input  logic        clk, rstn,
  input  logic        op,//op为0代表读，为1代表写
  input  logic        valid,
  input  logic        cacop_en,
  input  logic        uncache,
  input  logic        cacop_finish,
  input  logic        refill_enable,
  input  logic        replace_enable,
  input  logic        hit,
  input  logic        dirty,
  output logic        read_willing,
  output logic        write_willing,
  output logic        clear_miss,
  output logic [2:0]  index_sel
);

  localparam IDLE = 3'd0,
             CACOP = 3'd1,
             REPLACE = 3'd2,
             REFILL = 3'd3,
             CLEAR_MISS = 3'd4,
             HANDLE_INDEX_S2 = 3'd5;
             
  logic [2:0] cs, ns;
  logic uncache_read, uncache_write;

  assign uncache_read = uncache & ~op;
  assign uncache_write = uncache & op;

  assign read_willing = (cs == REFILL);
  assign write_willing = (cs == REPLACE);
  assign clear_miss = (cs == CLEAR_MISS);
  assign index_sel[0] = ~(index_sel[1] | index_sel[2]);
  assign index_sel[1] = clear_miss;
  assign index_sel[2] = (cs == REFILL);


  always @(posedge clk) begin
    if (! rstn) begin
      cs <= IDLE;
    end
    else cs <= ns;
  end

  always @(*) begin
    case (cs) 
      IDLE: begin
        if (cacop_en) ns = CACOP;
        else if (! hit & valid) 
          if (dirty) ns = REPLACE;
          else ns = REFILL;
        else ns = IDLE;
      end 
      REPLACE: begin
        if (replace_enable) begin
          if (uncache_write) ns = IDLE;
          else ns = REFILL;
        end
        else ns = REPLACE;
      end
      REFILL: begin
        if (refill_enable) ns = CLEAR_MISS;
        else ns = REFILL;
      end
      CLEAR_MISS: ns = HANDLE_INDEX_S2;
      HANDLE_INDEX_S2: ns = IDLE;
      CACOP: begin
        if (cacop_finish) ns = IDLE;
        else ns = CACOP;
      end
    endcase
  end
endmodule