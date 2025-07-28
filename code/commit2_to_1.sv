module commit2_to_1 (
  input  clk,
  input  rst,
  input  enq_0_valid,
  input  enq_1_valid,
  input  [4:0] enq_0_rd,
  input  [4:0] enq_1_rd,
  input  [31:0] enq_0_wdata,
  input  [31:0] enq_1_wdata,
  input  [31:0] enq_0_pc,
  input  [31:0] enq_1_pc,
  input  [21:0] enq_0_op,
  input  [21:0] enq_1_op,
  input  [4:0] enq_0_func,
  input  [4:0] enq_1_func,
  input  [31:0] enq_0_inst,
  input  [31:0] enq_1_inst,
  input enq_0_wen,
  input enq_1_wen,

  output full,

  input deq_ready,
  output  deq_valid,
  output  [4:0] deq_rd,
  output  [31:0] deq_wdata,
  output  [31:0] deq_pc,
  output  [21:0] deq_op,
  output  [4:0] deq_func,
  output  [31:0] deq_inst,
  output   deq_wen
);

reg [1:0] enqPtr_0;
reg [1:0] enqPtr_1;
reg [1:0] deqPtr_0;

wire IndexFIFO_0_wen;
wire IndexFIFO_0_enq_ready;
wire IndexFIFO_0_enq_valid;
wire [4:0] IndexFIFO_0_enq_rd;
wire [31:0] IndexFIFO_0_enq_wdata;
wire [31:0] IndexFIFO_0_enq_pc;
wire [21:0] IndexFIFO_0_enq_op;
wire [4:0] IndexFIFO_0_enq_func;
wire [31:0] IndexFIFO_0_enq_inst;

wire IndexFIFO_0_deq_ready;
wire IndexFIFO_0_deq_valid;
wire [4:0] IndexFIFO_0_deq_rd;
wire [31:0] IndexFIFO_0_deq_wdata;
wire [31:0] IndexFIFO_0_deq_pc;
wire [21:0] IndexFIFO_0_deq_op;
wire [4:0] IndexFIFO_0_deq_func;
wire [31:0] IndexFIFO_0_deq_inst;
wire IndexFIFO_0_deq_wen;

wire IndexFIFO_1_wen;
wire IndexFIFO_1_enq_ready;
wire IndexFIFO_1_enq_valid;
wire [4:0] IndexFIFO_1_enq_rd;
wire [31:0] IndexFIFO_1_enq_wdata;
wire [31:0] IndexFIFO_1_enq_pc;
wire [21:0] IndexFIFO_1_enq_op;
wire [4:0] IndexFIFO_1_enq_func;
wire [31:0] IndexFIFO_1_enq_inst;
wire IndexFIFO_1_deq_ready;
wire IndexFIFO_1_deq_valid;
wire [4:0] IndexFIFO_1_deq_rd;
wire [31:0] IndexFIFO_1_deq_wdata;
wire [31:0] IndexFIFO_1_deq_pc;
wire [21:0] IndexFIFO_1_deq_op;
wire [4:0] IndexFIFO_1_deq_func;
wire [31:0] IndexFIFO_1_deq_inst;
wire IndexFIFO_1_deq_wen;

wire allEnqReady = IndexFIFO_0_enq_ready & IndexFIFO_1_enq_ready;
wire [1:0] counter = (enq_1_valid & allEnqReady)?2'h2:
                        {1'h0,enq_0_valid&allEnqReady};
    reg [1:0]enqPtr_0_T;

    always @(*) begin
        casez (counter)
            2'b00: 
                enqPtr_0_T = enqPtr_0;
            2'b01:
                enqPtr_0_T = {enqPtr_0[0], enqPtr_0[1]};
            default: enqPtr_0_T = enqPtr_0;
        endcase
    end

    reg [1:0]enqPtr_1_T;

    always @(*) begin
        casez (counter)
            2'b00: 
                enqPtr_1_T = enqPtr_1;
            2'b01:
                enqPtr_1_T = {enqPtr_1[0], enqPtr_1[1]};
            default: enqPtr_1_T = enqPtr_1;
        endcase
    end

    reg [1:0] deqPtr_0_T;
    always @(*) begin
        casez ((deqPtr_0[0] & IndexFIFO_0_deq_valid | deqPtr_0[1]
             & IndexFIFO_1_deq_valid)
              & deq_ready)
            1'b1: deqPtr_0_T = {deqPtr_0[0], deqPtr_0[1]};
            1'b0: deqPtr_0_T = deqPtr_0;
            default: deqPtr_0_T = deqPtr_0;
        endcase
    end

        always @(posedge clk) begin
        if (rst) begin
            enqPtr_0 <= 2'h1;
            enqPtr_1 <= 2'h2;
            deqPtr_0 <= 2'h1;
        end
        else begin
        if (allEnqReady) begin
            enqPtr_0 <= enqPtr_0_T;
            enqPtr_1 <= enqPtr_1_T;
        end
        deqPtr_0 <= deqPtr_0_T;
        end
    end

    assign IndexFIFO_0_enq_valid = ((enqPtr_0[0] & enq_0_valid) | (enqPtr_1[0] & enq_1_valid)) & allEnqReady;
    assign IndexFIFO_0_enq_rd = {32{enqPtr_0[0]}} & enq_0_rd | {32{enqPtr_1[0]}} & enq_1_rd;
    assign IndexFIFO_0_enq_wdata = {32{enqPtr_0[0]}} & enq_0_wdata | {32{enqPtr_1[0]}} & enq_1_wdata;
    assign IndexFIFO_0_enq_pc = {32{enqPtr_0[0]}} & enq_0_pc | {32{enqPtr_1[0]}} & enq_1_pc;
    assign IndexFIFO_0_enq_op = {22{enqPtr_0[0]}} & enq_0_op | {22{enqPtr_1[0]}} & enq_1_op;
    assign IndexFIFO_0_enq_func = {5{enqPtr_0[0]}} & enq_0_func | {5{enqPtr_1[0]}} & enq_1_func;
    assign IndexFIFO_0_enq_inst = {32{enqPtr_0[0]}} & enq_0_inst | {32{enqPtr_1[0]}} & enq_1_inst;
    assign IndexFIFO_0_wen = enqPtr_0[0] & enq_0_wen | enqPtr_1[0] & enq_1_wen;

    assign IndexFIFO_0_deq_ready = deq_ready & deqPtr_0[0];

IndexFIFO_2_1  IndexFIFO_2_1_inst_1 (
    .clk(clk),
    .rst(rst),
    .enq_wen(IndexFIFO_0_wen),
    .enq_ready(IndexFIFO_0_enq_ready),
    .enq_valid(IndexFIFO_0_enq_valid),
    .enq_rd(IndexFIFO_0_enq_rd),
    .enq_wdata(IndexFIFO_0_enq_wdata),
    .enq_pc(IndexFIFO_0_enq_pc),
    .enq_op(IndexFIFO_0_enq_op),
    .enq_func(IndexFIFO_0_enq_func),
    .enq_inst(IndexFIFO_0_enq_inst),
    .deq_ready(IndexFIFO_0_deq_ready),
    .deq_valid(IndexFIFO_0_deq_valid),
    .deq_rd(IndexFIFO_0_deq_rd),
    .deq_wdata(IndexFIFO_0_deq_wdata),
    .deq_pc(IndexFIFO_0_deq_pc),
    .deq_op(IndexFIFO_0_deq_op),
    .deq_func(IndexFIFO_0_deq_func),
    .deq_inst(IndexFIFO_0_deq_inst),
    .deq_wen(IndexFIFO_0_deq_wen)
  );

    assign IndexFIFO_1_enq_valid = ((enqPtr_0[1] & enq_0_valid) | (enqPtr_1[1] & enq_1_valid)) & allEnqReady;
    assign IndexFIFO_1_enq_rd = {32{enqPtr_0[1]}} & enq_0_rd | {32{enqPtr_1[1]}} & enq_1_rd;
    assign IndexFIFO_1_enq_wdata = {32{enqPtr_0[1]}} & enq_0_wdata | {32{enqPtr_1[1]}} & enq_1_wdata;
    assign IndexFIFO_1_enq_pc = {32{enqPtr_0[1]}} & enq_0_pc | {32{enqPtr_1[1]}} & enq_1_pc;
    assign IndexFIFO_1_enq_op = {22{enqPtr_0[1]}} & enq_0_op | {22{enqPtr_1[1]}} & enq_1_op;
    assign IndexFIFO_1_enq_func = {5{enqPtr_0[1]}} & enq_0_func | {5{enqPtr_1[1]}} & enq_1_func;
    assign IndexFIFO_1_enq_inst = {32{enqPtr_0[1]}} & enq_0_inst | {32{enqPtr_1[1]}} & enq_1_inst;
    assign IndexFIFO_1_wen = enqPtr_0[1] & enq_0_wen | enqPtr_1[1] & enq_1_wen;

    assign IndexFIFO_1_deq_ready = deq_ready & deqPtr_0[1];

IndexFIFO_2_1  IndexFIFO_2_1_inst_2 (
    .clk(clk),
    .rst(rst),
    .enq_wen(IndexFIFO_1_wen),
    .enq_ready(IndexFIFO_1_enq_ready),
    .enq_valid(IndexFIFO_1_enq_valid),
    .enq_rd(IndexFIFO_1_enq_rd),
    .enq_wdata(IndexFIFO_1_enq_wdata),
    .enq_pc(IndexFIFO_1_enq_pc),
    .enq_op(IndexFIFO_1_enq_op),
    .enq_func(IndexFIFO_1_enq_func),
    .enq_inst(IndexFIFO_1_enq_inst),
    .deq_ready(IndexFIFO_1_deq_ready),
    .deq_valid(IndexFIFO_1_deq_valid),
    .deq_rd(IndexFIFO_1_deq_rd),
    .deq_wdata(IndexFIFO_1_deq_wdata),
    .deq_pc(IndexFIFO_1_deq_pc),
    .deq_op(IndexFIFO_1_deq_op),
    .deq_func(IndexFIFO_1_deq_func),
    .deq_inst(IndexFIFO_1_deq_inst),
    .deq_wen(IndexFIFO_1_deq_wen)
  );

  assign full = ~allEnqReady;
  assign deq_rd = ({32{deqPtr_0[0]}} & IndexFIFO_0_deq_rd) | ({32{deqPtr_0[1]}} & IndexFIFO_1_deq_rd);
  assign deq_wdata = ({32{deqPtr_0[0]}} & IndexFIFO_0_deq_wdata) | ({32{deqPtr_0[1]}} & IndexFIFO_1_deq_wdata);
  assign deq_pc = ({32{deqPtr_0[0]}} & IndexFIFO_0_deq_pc) | ({32{deqPtr_0[1]}} & IndexFIFO_1_deq_pc);
  assign deq_op = ({22{deqPtr_0[0]}} & IndexFIFO_0_deq_op) | ({22{deqPtr_0[1]}} & IndexFIFO_1_deq_op);
  assign deq_func = ({5{deqPtr_0[0]}} & IndexFIFO_0_deq_func) | ({5{deqPtr_0[1]}} & IndexFIFO_1_deq_func);
  assign deq_inst = ({32{deqPtr_0[0]}} & IndexFIFO_0_deq_inst) | ({32{deqPtr_0[1]}} & IndexFIFO_1_deq_inst);
    assign deq_wen = (deqPtr_0[0] & IndexFIFO_0_deq_wen) | (deqPtr_0[1] & IndexFIFO_1_deq_wen);
  
  assign deq_valid = (deqPtr_0[0] & IndexFIFO_0_deq_valid) | (deqPtr_0[1] & IndexFIFO_1_deq_valid);

endmodule