module mmu_icache #(
  parameter WIDTH = 32
)(
  input  logic [WIDTH-1:0] vaddr,
  //input  logic             CRMD_DA,
  //input  logic             CRMD_PG,
  //input  logic [1:0]       CRMD_DATF,
  //input  logic [2:0]       DMW0_PSEG,
  //input  logic [2:0]       DMW1_PSEG,
  //input  logic [2:0]       DMW0_VSEG,
  //input  logic [2:0]       DMW1_VSEG,
  //input  logic [1:0]       CRMD_PLA,
  //input  logic             DMW0_PLV0,
  //input  logic             DMW1_PLV0,
  //input  logic             DMW0_PLV3,
  //input  logic             DMW1_PLV3,
  //input  logic [1:0]       TLB_MAT, 
  output logic             uncache,
  output logic [WIDTH-1:0] paddr
);

  // assign uncache = (CRMD_DA & ~(|CRMD_DATF)) | 
  //                  (CRMD_PG & (vaddr[WIDTH-1:WIDTH-3]==DMW0_VSEG & ((~(|CRMD_PLA) & DMW0_PLV0) | (&CRMD_PLA & DMW0_PLV3)))
  //                  | (vaddr[WIDTH-1:WIDTH-3]==DMW1_VSEG & ((~(|CRMD_PLA) & DMW1_PLV0) | (&CRMD_PLA & DMW1_PLV3))));
  //                  //| ~(|TLB_MAT);

  // always @(*) begin
  //   if (CRMD_DA) paddr = vaddr;
  //   else if (CRMD_PG) begin
  //     if ((vaddr[WIDTH-1:WIDTH-3]==DMW0_VSEG & ((~(|CRMD_PLA) & DMW0_PLV0) | (&CRMD_PLA & DMW0_PLV3)))) paddr = {DMW0_PSEG, vaddr[WIDTH-4:0]};
  //     else if ((vaddr[WIDTH-1:WIDTH-3]==DMW1_VSEG & ((~(|CRMD_PLA) & DMW1_PLV0) | (&CRMD_PLA & DMW1_PLV3)))) paddr = {DMW1_PSEG, vaddr[WIDTH-4:0]};
  //     else paddr = vaddr;
  //   end
  //   else paddr = vaddr;
  // end

  assign uncache = 1'b0;
  assign paddr = vaddr;

endmodule