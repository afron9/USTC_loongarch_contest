`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/06/05 17:26:25
// Design Name: 
// Module Name: booth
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


module booth(
    input [63:0]a,
    input [2:0]b,
    output reg[63:0]out,
    output add1
    );


    

    always @(a,b) begin
        case (b)
            3'b000: out = 64'b0;
            3'b111: out = 64'b0;
            3'b001: out = a;//x
            3'b010: out = a;//x
            3'b011: out = {a[62:0], 1'h0};//2x
            3'b100: out = {~(a[62:0]), 1'b1};//-2x
            3'b101: out =~a;//-x
            3'b110: out = ~a;
            default: out = 64'b0;
        endcase
        
    end
    assign add1 = ((b == 3'b100) || (b == 3'b101) || (b == 3'b110));
endmodule
