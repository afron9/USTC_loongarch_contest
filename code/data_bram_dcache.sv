`timescale 1ns / 1ps
//  Xilinx Simple Dual Port 1 Clock RAM with Byte-write
//  This code implements a parameterizable SDP dual clock memory.
//  If a reset or enable is not necessary, it may be tied off or removed from the code.


module data_bram_dcache #(
  parameter NBCOL = 4,                           // Specify number of columns (number of bytes)
  parameter COLWIDTH = 9,                        // Specify column width (byte width, typically 8 or 9)
  parameter RAMDEPTH = 1024                     // Specify RAM depth (number of entries)
) (
  input [clogb2(RAMDEPTH-1)-1:0] addra,   // Port A address bus, width determined from RAMDEPTH
  input [clogb2(RAMDEPTH-1)-1:0] addrb,   // Port B address bus, width determined from RAMDEPTH
  input [(NBCOL*COLWIDTH)-1:0] dina,   // Port A RAM input data
  input [(NBCOL*COLWIDTH)-1:0] dinb,   // Port B RAM input data
  input clka,                            // Clock
  input [NBCOL-1:0] wea,                // Port A write enable
  input [NBCOL-1:0] web,                // Port B write enable
  input ena,                             // Port A RAM Enable, for additional power savings, disable port when not in use
  input enb,                             // Port B RAM Enable, for additional power savings, disable port when not in use
  output [(NBCOL*COLWIDTH)-1:0] douta, // Port A RAM output data
  output [(NBCOL*COLWIDTH)-1:0] doutb  // Port B RAM output data
);

  reg [(NBCOL*COLWIDTH)-1:0] BRAM [RAMDEPTH-1:0];
  reg [(NBCOL*COLWIDTH)-1:0] ramDataA = {(NBCOL*COLWIDTH){1'b0}};
  reg [(NBCOL*COLWIDTH)-1:0] ramDataB = {(NBCOL*COLWIDTH){1'b0}};

  // The following code either initializes the memory values to a specified file or to all zeros to match hardware
  generate
      integer ramIndex;
      initial
        for (ramIndex = 0; ramIndex < RAMDEPTH; ramIndex = ramIndex + 1)
          BRAM[ramIndex] = {(NBCOL*COLWIDTH){1'b0}};
  endgenerate

  always @(posedge clka)
    if (ena) begin
      ramDataA <= BRAM[addra];
    end

  always @(posedge clka)
    if (enb) begin
      ramDataB <= BRAM[addrb];
    end

  generate
  genvar i;
     for (i = 0; i < NBCOL; i = i+1) begin: byteWrite
       always @(posedge clka)
         if (ena)
           if (wea[i])
             BRAM[addra][(i+1)*COLWIDTH-1:i*COLWIDTH] <= dina[(i+1)*COLWIDTH-1:i*COLWIDTH];
       always @(posedge clka)
         if (enb)
           if (web[i])
             BRAM[addrb][(i+1)*COLWIDTH-1:i*COLWIDTH] <= dinb[(i+1)*COLWIDTH-1:i*COLWIDTH];
end
  endgenerate

  generate
      // The following is a 1 clock cycle read latency at the cost of a longer clock-to-out timing
       assign douta = ramDataA;
       assign doutb = ramDataB;
  endgenerate

  //  The following function calculates the address width based on specified RAM depth
  function integer clogb2;
    input integer depth;
      for (clogb2=0; depth>0; clogb2=clogb2+1)
        depth = depth >> 1;
  endfunction


endmodule