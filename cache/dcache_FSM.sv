module dcache_FSM(
  input  logic        clk, rstn,
  input  logic        op,//op为0代表读，为1代表写
  input  logic        valid,
  input  logic [31:0] addr,
  input  logic [31:0] write_data,
  input  logic        cacop_en,
  input  logic        uncache,
  input  logic        arready,
  input  logic        awready,
  input  logic        rvalid,
  input  logic        wready,
  input  logic        cacop_finish,
  input  logic        refill_finish,
  input  logic        replace_finish,
  input  logic        hit,
  input  logic        dirty,
  output logic        arvalid,
  output logic        awvalid,
  output logic        rready,
  output logic        wvalid,
  output logic [31:0] read_data,
  output logic        data_ok,
  output logic        addr_ok
);

  localparam IDLE = 3'd0,
             CACOP = 3'd1,
             LOOK_UP = 3'd2,
             REPLACE = 3'd3,
             REPLACE_DATA = 3'd4,
             REFILL = 3'd5,
             REFILL_DATA = 3'd6;
             
  logic [2:0] cs, ns;
  logic uncache_read, uncache_write;
//一定不能根据ready是否为1来置valid

  assign uncache_read = uncache & ~op;
  assign uncache_write = uncache & op;
  assign arvalid = (cs == REFILL) ? 1'b1 : 1'b0;
  assign awvalid = (cs == REPLACE) ? 1'b1 : 1'b0;
  assign rready = (ns == REFILL_DATA) ? 1'b1 : 1'b0;
  assign wvalid = (cs == REPLACE_DATA) ? 1'b1 : 1'b0;

  assign data_ok = (cs == IDLE || (cs == LOOK_UP && hit)) ? 1'b1 : 1'b0;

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
        else if (uncache_read) ns = REFILL;
        else if (uncache_write) ns = REPLACE;
        else if (valid) ns = LOOK_UP;
        else ns = IDLE;
      end
      CACOP: begin
        if (cacop_finish)
          ns = IDLE;
        else ns = CACOP;
      end
      LOOK_UP: begin
        if (hit) ns = IDLE;
        else if (dirty) ns = REPLACE;
        else ns = REFILL;
      end
      REPLACE: begin
        if (! awready) ns = REPLACE;
        else ns = REPLACE_DATA;
      end
      REPLACE_DATA: begin
        if (! replace_finish) ns = REPLACE_DATA;
        else if (uncache_write) ns = IDLE;
        else ns = REFILL;
      end
      REFILL: begin
        if (! arready) ns = REFILL;
        else ns = REFILL_DATA;
      end
      REFILL_DATA: begin
        if (! refill_finish) ns = REFILL_DATA;
        else ns = IDLE;
      end
      default: 
        ns = IDLE;
    endcase
  end
endmodule