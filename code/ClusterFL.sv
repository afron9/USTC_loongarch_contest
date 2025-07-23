`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/06/04 15:31:00
// Design Name: 
// Module Name: ClusterFL
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
`include "defs.vh"

module ClusterFL(
  input logic clock,
  input logic reset,
  input logic flush,
  
  input logic fl_enq_valid_0,
  input logic fl_enq_valid_1,
  input logic fl_enq_valid_2,
  input logic [`Preg_FL_Width-1:0] fl_enq_bits_0,
  input logic [`Preg_FL_Width-1:0] fl_enq_bits_1,
  input logic [`Preg_FL_Width-1:0] fl_enq_bits_2,
  // output logic fl_enq_ready_0,
  // output logic fl_enq_ready_1,
  // output logic fl_enq_ready_2,

  output logic [`Preg_FL_Width-1:0] fl_deq_bits_0,
  output logic [`Preg_FL_Width-1:0] fl_deq_bits_1,
  output logic [`Preg_FL_Width-1:0] fl_deq_bits_2,
  // output logic  fl_deq_valid_0,
  // output logic  fl_deq_valid_1,
  // output logic  fl_deq_valid_2,
  output logic fl_deq_valid,
  input logic fl_deq_ready_0,
  input logic fl_deq_ready_1,
  input logic fl_deq_ready_2,

  input logic [2:0] commit_Ptr_0,
  input logic [2:0] commit_Ptr_1,
  input logic [2:0] commit_Ptr_2

    );


    // dequeue signals
  logic fl_deq_ready_phy_0;
  logic fl_deq_ready_phy_1;
  logic fl_deq_ready_phy_2;

  logic fl_deq_valid_0;
  logic fl_deq_valid_1;
  logic fl_deq_valid_2;

  logic fl_deq_success_0;
  logic fl_deq_success_1;
  logic fl_deq_success_2;

  logic [2:0] deq_Ptr0;
  logic [2:0] deq_Ptr1;
  logic [2:0] deq_Ptr2;
  logic [2:0] counter;
  logic [2:0] casez_tmp;
  logic [2:0] casez_tmp_0;
  logic [2:0] casez_tmp_1;

  logic fifo_0_deq_ready;
  logic fifo_1_deq_ready;
  logic fifo_2_deq_ready;

  logic [`Preg_FL_Width-1:0] fifo_0_deq_bits;
  logic [`Preg_FL_Width-1:0] fifo_1_deq_bits;
  logic [`Preg_FL_Width-1:0] fifo_2_deq_bits;

  logic [`Preg_FL_Width-1:0] io_map_deq_bits_0;
  logic [`Preg_FL_Width-1:0] io_map_deq_bits_1;
  logic [`Preg_FL_Width-1:0] io_map_deq_bits_2;


  assign fl_deq_ready_phy_0 = fl_deq_ready_0 | fl_deq_ready_1 | fl_deq_ready_2;
  assign fl_deq_ready_phy_1 = (fl_deq_ready_0 & fl_deq_ready_1) |
                                (fl_deq_ready_0 & fl_deq_ready_2) |
                                (fl_deq_ready_1 & fl_deq_ready_2);
  assign fl_deq_ready_phy_2 = fl_deq_ready_0 & fl_deq_ready_1 & fl_deq_ready_2;

  assign fl_deq_valid = fl_deq_valid_0 & fl_deq_valid_1 & fl_deq_valid_2;

  assign fl_deq_success_0 = fl_deq_ready_phy_0 & fl_deq_valid;
  assign fl_deq_success_1 = fl_deq_ready_phy_1 & fl_deq_valid;
  assign fl_deq_success_2 = fl_deq_ready_phy_2 & fl_deq_valid;

  assign counter = {fl_deq_success_2, fl_deq_success_1, fl_deq_success_0};

  assign io_map_deq_bits_0 = {`Preg_FL_Width{deq_Ptr0[0]}} & fifo_0_deq_bits |
                              {`Preg_FL_Width{deq_Ptr0[1]}} & fifo_1_deq_bits |
                              {`Preg_FL_Width{deq_Ptr0[2]}} & fifo_2_deq_bits;
  assign io_map_deq_bits_1 = {`Preg_FL_Width{deq_Ptr1[0]}} & fifo_0_deq_bits |
                              {`Preg_FL_Width{deq_Ptr1[1]}} & fifo_1_deq_bits |
                              {`Preg_FL_Width{deq_Ptr1[2]}} & fifo_2_deq_bits;
  assign io_map_deq_bits_2 = {`Preg_FL_Width{deq_Ptr2[0]}} & fifo_0_deq_bits |
                              {`Preg_FL_Width{deq_Ptr2[1]}} & fifo_1_deq_bits |
                              {`Preg_FL_Width{deq_Ptr2[2]}} & fifo_2_deq_bits;

  assign fl_deq_bits_0 = {`Preg_FL_Width{fl_deq_ready_0}} & io_map_deq_bits_0;
  assign fl_deq_bits_1 = {`Preg_FL_Width{fl_deq_ready_1 & ~fl_deq_ready_0}} & io_map_deq_bits_0 |
                          {`Preg_FL_Width{fl_deq_ready_0 & fl_deq_ready_1}} & io_map_deq_bits_1;    
  assign fl_deq_bits_2 = {`Preg_FL_Width{fl_deq_ready_2 & fl_deq_ready_1 & fl_deq_ready_0}} & io_map_deq_bits_2|
                          {`Preg_FL_Width{fl_deq_ready_2 & ((~fl_deq_ready_1 & fl_deq_ready_0) | (fl_deq_ready_1 & ~fl_deq_ready_0))}} & io_map_deq_bits_1 |
                          {`Preg_FL_Width{fl_deq_ready_2 & ~fl_deq_ready_1 & ~fl_deq_ready_0}} & io_map_deq_bits_0;  
   

  always @ (*) begin
    casez (counter)
    3'b000: begin
      casez_tmp = deq_Ptr0;
    end
    3'b001: begin
      casez_tmp = {deq_Ptr0[1:0],deq_Ptr0[2]};
    end
    3'b011: begin
      casez_tmp = {deq_Ptr0[0],deq_Ptr0[2:1]};
    end
    3'b111: begin
      casez_tmp = deq_Ptr0;
    end
    default: begin
      casez_tmp = deq_Ptr0;
    end
    endcase
  end


  always @ (*) begin
    casez (counter)
    3'b000: begin
      casez_tmp_0 = deq_Ptr1;
    end
    3'b001: begin
      casez_tmp_0 = {deq_Ptr1[1:0],deq_Ptr1[2]};
    end
    3'b011: begin
      casez_tmp_0 = {deq_Ptr1[0],deq_Ptr1[2:1]};
    end
    3'b111: begin
      casez_tmp_0 = deq_Ptr1;
    end
    default: begin
      casez_tmp_0 = deq_Ptr1;
    end
  endcase
  end

  always @ (*) begin
    casez (counter)
    3'b000: begin
      casez_tmp_1 = deq_Ptr2;
    end
    3'b001: begin
      casez_tmp_1 = {deq_Ptr2[1:0],deq_Ptr2[2]};
    end
    3'b011: begin
      casez_tmp_1 = {deq_Ptr2[0],deq_Ptr2[2:1]};
    end
    3'b111: begin
      casez_tmp_1 = deq_Ptr2;
    end
    default: begin
      casez_tmp_1 = deq_Ptr2;
    end
    endcase
  end

  always @ (posedge clock) begin
    if(reset) begin
      deq_Ptr0 <= 3'b001;
      deq_Ptr1 <= 3'b010;
      deq_Ptr2 <= 3'b100;
    end
    else if(flush) begin
      deq_Ptr0 <= commit_Ptr_0;
      deq_Ptr1 <= commit_Ptr_1;
      deq_Ptr2 <= commit_Ptr_2;
    end
    else if(fl_deq_success_0) begin
      deq_Ptr0 <= casez_tmp;
      deq_Ptr1 <= casez_tmp_0;
      deq_Ptr2 <= casez_tmp_1;
    end
  end


  assign fifo_0_deq_ready = deq_Ptr0[0] & fl_deq_ready_phy_0 | 
                            deq_Ptr1[0] & fl_deq_ready_phy_1 |
                            deq_Ptr2[0] & fl_deq_ready_phy_2;
  assign fifo_1_deq_ready = deq_Ptr0[1] & fl_deq_ready_phy_0 | 
                            deq_Ptr1[1] & fl_deq_ready_phy_1 |
                            deq_Ptr2[1] & fl_deq_ready_phy_2;
  assign fifo_2_deq_ready = deq_Ptr0[2] & fl_deq_ready_phy_0 |
                            deq_Ptr1[2] & fl_deq_ready_phy_1 |
                            deq_Ptr2[2] & fl_deq_ready_phy_2;                     
 

  FIFO_FreeList  FIFO_FreeList_inst (
  .clk(clock),
  .rst(reset),
  .enq_valid(fl_enq_valid_0),
  .enq_bits(fl_enq_bits_0),
  .deq_ready(fifo_0_deq_ready),
  .deq_valid(fl_deq_valid_0),
  .deq_bits(fifo_0_deq_bits),
  .flush(flush)
  );

  FIFO_FreeList_1  FIFO_FreeList_1_inst (
    .clk(clock),
    .rst(reset),
    .enq_valid(fl_enq_valid_1),
    .enq_bits(fl_enq_bits_1),
    .deq_ready(fifo_1_deq_ready),
    .deq_valid(fl_deq_valid_1),
    .deq_bits(fifo_1_deq_bits),
    .flush(flush)
  );

  FIFO_FreeList_2  FIFO_FreeList_2_inst (
    .clk(clock),
    .rst(reset),
    .enq_valid(fl_enq_valid_2),
    .enq_bits(fl_enq_bits_2),
    .deq_ready(fifo_2_deq_ready),
    .deq_valid(fl_deq_valid_2),
    .deq_bits(fifo_2_deq_bits),
    .flush(flush)
  );
endmodule
