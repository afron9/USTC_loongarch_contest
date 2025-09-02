`timescale 1ns / 1ps
module mmu #(
  parameter WIDTH = 32
)(
  input  logic [WIDTH-1:0] vaddr_i,
  input  logic [WIDTH-1:0] vaddr_d,
  //input  logic             clk, rstn,
  //input  logic             valid,
  //input  logic [4:0]       func,
  input  logic             CRMD_DA,
  input  logic             CRMD_PG,
  input  logic [1:0]       CRMD_DATF,
  input  logic [1:0]       CRMD_DATM,
  input  logic [2:0]       DMW0_PSEG,
  input  logic [2:0]       DMW1_PSEG,
  input  logic [1:0]       DMW0_MAT,
  input  logic [1:0]       DMW1_MAT,
  input  logic [2:0]       DMW0_VSEG,
  input  logic [2:0]       DMW1_VSEG,
  input  logic [1:0]       CRMD_PLA,
  input  logic             DMW0_PLV0,
  input  logic             DMW1_PLV0,
  input  logic             DMW0_PLV3,
  input  logic             DMW1_PLV3,
  //input  logic [1:0]       TLB_MAT_i, 
  //input  logic [1:0]       TLB_MAT_d,
  output logic             uncache_i,
  output logic             uncache_d,
  output logic [WIDTH-1:0] paddr_i,
  output logic [WIDTH-1:0] paddr_d
  ,
  output logic i_uncache
);
assign i_uncache = uncache_i;
  assign uncache_i = (CRMD_DA & ~(|CRMD_DATF)) | 
                     (CRMD_PG & ((vaddr_i[WIDTH-1:WIDTH-3]==DMW0_VSEG & ((~(|CRMD_PLA) & DMW0_PLV0) | (&CRMD_PLA & DMW0_PLV3)) & ~(|DMW0_MAT))
                     | (vaddr_i[WIDTH-1:WIDTH-3]==DMW1_VSEG & ((~(|CRMD_PLA) & DMW1_PLV0) | (&CRMD_PLA & DMW1_PLV3)) & ~(|DMW1_MAT))));
  //                    | ~(|TLB_MAT_i);

  assign uncache_d = (CRMD_DA & ~(|CRMD_DATM)) | 
                     (CRMD_PG & ((vaddr_d[WIDTH-1:WIDTH-3]==DMW0_VSEG & ((~(|CRMD_PLA) & DMW0_PLV0) | (&CRMD_PLA & DMW0_PLV3)) & ~(|DMW0_MAT))
                     | (vaddr_d[WIDTH-1:WIDTH-3]==DMW1_VSEG & ((~(|CRMD_PLA) & DMW1_PLV0) | (&CRMD_PLA & DMW1_PLV3)) & ~(|DMW1_MAT)))) | (vaddr_d[WIDTH-1:WIDTH-3]==3'b111);
  //                    | ~(|TLB_MAT_d);

  // assign uncache_i = 1'b0;
  // assign uncache_d = 1'b0;

  //logic [19:0] tlb_addr_out_i, tlb_addr_out_d;

  // tlb  tlb_inst (
  //   .clk(clk),
  //   .rstn(rstn),
  //   .valid(valid),
  //   .func(func),
  //   .addr_in_i(addr_in_i),
  //   .addr_out_i(tlb_addr_out_i),
  //   .addr_in_d(addr_in_d),
  //   .addr_out_d(tlb_addr_out_d)
  // );

  // always @(*) begin
  //   if (CRMD_DA) paddr = vaddr;
  //   else if (CRMD_PG) begin
  //     if ((vaddr[WIDTH-1:WIDTH-3]==DMW0_VSEG & ((~(|CRMD_PLA) & DMW0_PLV0) | (&CRMD_PLA & DMW0_PLV3)))) paddr = {DMW0_PSEG, vaddr[WIDTH-4:0]};
  //     else if ((vaddr[WIDTH-1:WIDTH-3]==DMW1_VSEG & ((~(|CRMD_PLA) & DMW1_PLV0) | (&CRMD_PLA & DMW1_PLV3)))) paddr = {DMW1_PSEG, vaddr[WIDTH-4:0]};
  //     else paddr = vaddr;
  //   end
  //   else paddr = vaddr;
  // end

  always @(*) begin
    if (CRMD_DA) paddr_i = vaddr_i;
    else if (CRMD_PG) begin
      if ((vaddr_i[WIDTH-1:WIDTH-3]==DMW0_VSEG & ((~(|CRMD_PLA) & DMW0_PLV0) | (&CRMD_PLA & DMW0_PLV3)))) paddr_i = {DMW0_PSEG, vaddr_i[WIDTH-4:0]};
      else if ((vaddr_i[WIDTH-1:WIDTH-3]==DMW1_VSEG & ((~(|CRMD_PLA) & DMW1_PLV0) | (&CRMD_PLA & DMW1_PLV3)))) paddr_i = {DMW1_PSEG, vaddr_i[WIDTH-4:0]};
      else paddr_i = vaddr_i;
    end
    else paddr_i = vaddr_i;
      
    if (CRMD_DA) paddr_d = vaddr_d;
    else if (CRMD_PG) begin
      if ((vaddr_d[WIDTH-1:WIDTH-3]==DMW0_VSEG & ((~(|CRMD_PLA) & DMW0_PLV0) | (&CRMD_PLA & DMW0_PLV3)))) paddr_d = {DMW0_PSEG, vaddr_d[WIDTH-4:0]};
      else if ((vaddr_d[WIDTH-1:WIDTH-3]==DMW1_VSEG & ((~(|CRMD_PLA) & DMW1_PLV0) | (&CRMD_PLA & DMW1_PLV3)))) paddr_d = {DMW1_PSEG, vaddr_d[WIDTH-4:0]};
      else paddr_d = vaddr_d;
    end
    else paddr_d = vaddr_d;
  end

endmodule