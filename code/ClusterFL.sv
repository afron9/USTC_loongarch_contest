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
  output logic fl_enq_ready_0,
  output logic fl_enq_ready_1,
  output logic fl_enq_ready_2,

  output logic [`Preg_FL_Width-1:0] fl_deq_bits_0,
  output logic [`Preg_FL_Width-1:0] fl_deq_bits_1,
  output logic [`Preg_FL_Width-1:0] fl_deq_bits_2,
  // output logic  fl_deq_valid_0,
  // output logic  fl_deq_valid_1,
  // output logic  fl_deq_valid_2,
  output logic fl_deq_valid,
  input logic fl_deq_ready_0,
  input logic fl_deq_ready_1,
  input logic fl_deq_ready_2

    );
  logic fl_deq_ready_phy_0;
  logic fl_deq_ready_phy_1;
  logic fl_deq_ready_phy_2;

<<<<<<< Updated upstream
  logic fl_deq_success_0;
  logic fl_deq_success_1;
  logic fl_deq_success_2;

  logic [2:0] deq_Ptr0;
  logic [2:0] deq_Ptr1;
  logic [2:0] deq_Ptr2;
  logic [2:0] counter;
  logic casez_tmp;
  logic casez_tmp_0;
  logic casez_tmp_1;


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

  always @ (*) begin
    casez(counter)
    endcase
  end
=======
    logic fifo_2_enq_valid;

>>>>>>> Stashed changes
    FIFO # (
        .DATA_WIDTH(`Preg_FL_Width),
        .DEPTH(`Preg_FL_Depth),
        .PREG(1),
        .IQ(0),
        .START_NUM(7'h20)
      )
      FIFO_inst_4 (
        .clock(clock),
        .reset(reset),
        .enq_valid(fl_enq_valid_0),
        .enq_bits(fl_enq_bits_0),
        .enq_ready(fl_enq_ready_0),
        .deq_bits(fl_deq_bits_0),
        .deq_valid(fl_deq_valid_0),
        .deq_ready(fl_deq_ready_0),
        .flush(flush)
      );

      FIFO # (
        .DATA_WIDTH(`Preg_FL_Width),
        .DEPTH(`Preg_FL_Depth),
        .PREG(1),
        .IQ(0),
        .START_NUM(7'h2C)
      )
      FIFO_inst_5 (
        .clock(clock),
        .reset(reset),
        .enq_valid(fl_enq_valid_1),
        .enq_bits(fl_enq_bits_1),
        .enq_ready(fl_enq_ready_1),
        .deq_bits(fl_deq_bits_1),
        .deq_valid(fl_deq_valid_1),
        .deq_ready(fl_deq_ready_1),
        .flush(flush)
      );

      FIFO # (
        .DATA_WIDTH(`Preg_FL_Width),
        .DEPTH(`Preg_FL_Depth),
        .PREG(1),
        .IQ(0),
        .START_NUM(7'h38)
      )
      FIFO_inst_6 (
        .clock(clock),
        .reset(reset),
        .enq_valid(fl_enq_valid_2),
        .enq_bits(fl_enq_bits_2),
        .enq_ready(fl_enq_ready_2),
        .deq_bits(fl_deq_bits_2),
        .deq_valid(fl_deq_valid_2),
        .deq_ready(fl_deq_ready_2),
        .flush(flush)
      );
endmodule
