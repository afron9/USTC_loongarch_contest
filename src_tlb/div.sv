`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/06/26 16:11:35
// Design Name: 
// Module Name: div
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

module div (
    input clock,
    input reset,
    // Inputs
    input [31:0] src1,
    input [31:0] src2,
    input [2:0] op,
    output [31:0] res,
    output busy,
    input flush,
    output ready
);


    wire en;
    wire signSrc1;
    wire signSrc2;
    wire resSign;
    reg [64:0] rmdReg;
    reg [32:0] divReg;
    wire [31:0] src1Neg;
    wire [31:0] src2Neg;
    wire [31:0] src1Abs;
    wire [31:0] src2Abs;
    reg [4:0] src1LeadingZeros;
    reg [4:0] src2LeadingZeros;
    wire [31:0] quotientS2;
    wire [31:0] remainderS2;

    reg [2:0]op_S1;
    reg [31:0] src1_S1;
    reg en_S1;
    reg signSrc1_S1;
    reg signSrc2_S1;
    reg resSign_S1;
    reg [31:0] src1Abs_S1;
    reg [31:0] src2Abs_S1;
    reg [4:0] src1LeadingZeros_S1;
    reg [4:0] src2LeadingZeros_S1;
    always @(posedge clock ) begin
      en_S1 <= en&(~flush);
      signSrc1_S1 <= signSrc1;
      signSrc2_S1 <= signSrc2;
      resSign_S1 <= resSign;
      src1Abs_S1 <= src1Abs;
      src2Abs_S1 <= src2Abs;
      src1LeadingZeros_S1 <= src1LeadingZeros;
      src2LeadingZeros_S1 <= src2LeadingZeros;
      src1_S1 <= src1;
      op_S1 <= op;
    end


    assign en = op[2]&(~flush);
    assign signSrc1 = src1[31];
    assign signSrc2 = src2[31];
    assign resSign = (op == 3'b100) ? (signSrc1 ^ signSrc2) : 
                    (op == 3'b101) ? signSrc1 :
                    1'b0;
    

    assign src2Neg = ~src2 + 1'b1; // Using simple negation for src2Neg
    assign src1Neg = ~src1 + 1'b1; // Using simple negation for src1Neg 
    
    assign src1Abs = ((op == 3'b100 || op == 3'b101) && signSrc1) ? src1Neg : src1;
    assign src2Abs = ((op == 3'b100 || op == 3'b101) && signSrc2) ? src2Neg : src2;

    reg [31:0]src1_T;
    reg res_sign;
    
    always @(*) begin
      if(src1Abs[31])begin
        src1LeadingZeros = 5'd0;
      end
      else if(src1Abs[30])begin
        src1LeadingZeros = 5'd1;
      end
      else if(src1Abs[29])begin
        src1LeadingZeros = 5'd2;
      end
      else if(src1Abs[28])begin
        src1LeadingZeros = 5'd3;
      end
      else if(src1Abs[27])begin
        src1LeadingZeros = 5'd4;
      end
      else if(src1Abs[26])begin
        src1LeadingZeros = 5'd5;
      end
      else if(src1Abs[25])begin
        src1LeadingZeros = 5'd6;
      end
      else if(src1Abs[24])begin
        src1LeadingZeros = 5'd7;
      end
      else if(src1Abs[23])begin
        src1LeadingZeros = 5'd8;
      end
      else if(src1Abs[22])begin
        src1LeadingZeros = 5'd9;
      end
      else if(src1Abs[21])begin
        src1LeadingZeros = 5'd10;
      end
      else if(src1Abs[20])begin
        src1LeadingZeros = 5'd11;
      end
      else if(src1Abs[19])begin
        src1LeadingZeros = 5'd12;
      end
      else if(src1Abs[18])begin
        src1LeadingZeros = 5'd13;
      end
      else if(src1Abs[17])begin
        src1LeadingZeros = 5'd14;
      end
      else if(src1Abs[16])begin //src1Abs[16:0] != 0 
        src1LeadingZeros = 5'd15; // All bits are zero, leading zeros is max.
      end
      else if(src1Abs[15])begin
        src1LeadingZeros = 5'd16;
      end
      else if(src1Abs[14])begin
        src1LeadingZeros = 5'd17;
      end
      else if(src1Abs[13])begin
        src1LeadingZeros = 5'd18;
      end
      else if(src1Abs[12])begin
        src1LeadingZeros = 5'd19;
      end
      else if(src1Abs[11])begin
        src1LeadingZeros = 5'd20;
      end
      else if(src1Abs[10])begin
        src1LeadingZeros = 5'd21;
      end
      else if(src1Abs[9])begin
        src1LeadingZeros = 5'd22;
      end
      else if(src1Abs[8])begin
        src1LeadingZeros = 5'd23;
      end
      else if(src1Abs[7])begin
        src1LeadingZeros = 5'd24;
      end
      else if(src1Abs[6])begin
        src1LeadingZeros = 5'd25;
      end
      else if(src1Abs[5])begin
        src1LeadingZeros = 5'd26;
      end
      else if(src1Abs[4])begin
        src1LeadingZeros = 5'd27;
      end
      else if(src1Abs[3])begin
        src1LeadingZeros = 5'd28;
      end
      else if(src1Abs[2])begin
        src1LeadingZeros = 5'd29;
      end
      else if(src1Abs[1])begin
        src1LeadingZeros = 5'd30;
      end 
      else if(src1Abs[0])begin //src1Abs[0] == 0 
        src1LeadingZeros = 5'd31; // All bits are zero, leading zeros is max.
      end
      else begin
        src1LeadingZeros = 5'd31; // Default case, all bits are zero.
      end

    end

    always @(*) begin
      if(src2Abs[31])begin
        src2LeadingZeros = 5'd0;
      end
      else if(src2Abs[30])begin
        src2LeadingZeros = 5'd1;
      end
      else if(src2Abs[29])begin
        src2LeadingZeros = 5'd2;
      end
      else if(src2Abs[28])begin
        src2LeadingZeros = 5'd3;
      end
      else if(src2Abs[27])begin
        src2LeadingZeros = 5'd4;
      end
      else if(src2Abs[26])begin
        src2LeadingZeros = 5'd5;
      end
      else if(src2Abs[25])begin
        src2LeadingZeros = 5'd6;
      end
      else if(src2Abs[24])begin
        src2LeadingZeros = 5'd7;
      end
      else if(src2Abs[23])begin
        src2LeadingZeros = 5'd8;
      end
      else if(src2Abs[22])begin
        src2LeadingZeros = 5'd9;
      end
      else if(src2Abs[21])begin
        src2LeadingZeros = 5'd10;
      end
      else if(src2Abs[20])begin
        src2LeadingZeros = 5'd11;
      end
      else if(src2Abs[19])begin
        src2LeadingZeros = 5'd12;
      end
      else if(src2Abs[18])begin
        src2LeadingZeros = 5'd13;
      end
      else if(src2Abs[17])begin
        src2LeadingZeros = 5'd14;
      end
      else if(src2Abs[16])begin //src1Abs[16:0] != 0 
        src2LeadingZeros = 5'd15; // All bits are zero, leading zeros is max.
      end
      else if(src2Abs[15])begin
        src2LeadingZeros = 5'd16;
      end
      else if(src2Abs[14])begin
        src2LeadingZeros = 5'd17;
      end
      else if(src2Abs[13])begin
        src2LeadingZeros = 5'd18;
      end
      else if(src2Abs[12])begin
        src2LeadingZeros = 5'd19;
      end
      else if(src2Abs[11])begin
        src2LeadingZeros = 5'd20;
      end
      else if(src2Abs[10])begin
        src2LeadingZeros = 5'd21;
      end
      else if(src2Abs[9])begin
        src2LeadingZeros = 5'd22;
      end
      else if(src2Abs[8])begin
        src2LeadingZeros = 5'd23;
      end
      else if(src2Abs[7])begin
        src2LeadingZeros = 5'd24;
      end
      else if(src2Abs[6])begin
        src2LeadingZeros = 5'd25;
      end
      else if(src2Abs[5])begin
        src2LeadingZeros = 5'd26;
      end
      else if(src2Abs[4])begin
        src2LeadingZeros = 5'd27;
      end
      else if(src2Abs[3])begin
        src2LeadingZeros = 5'd28;
      end
      else if(src2Abs[2])begin
        src2LeadingZeros = 5'd29;
      end
      else if(src2Abs[1])begin
        src2LeadingZeros = 5'd30;
      end 
      else if(src2Abs[0])begin //src1Abs[0] == 0 
        src2LeadingZeros = 5'd31; // All bits are zero, leading zeros is max.
      end
      else begin
        src2LeadingZeros = 5'd31; // Default case, all bits are zero.
      end
    end

    
localparam IDLE = 2'b00, 
           BUSY = 2'b01, 
           DONE = 2'b10;

reg [1:0] state;
reg [1:0] next_state;
always @(posedge clock or posedge reset) begin
    if (reset) begin
        state <= IDLE;
    end else begin
        state <= next_state;
    end
end
always @(*) begin
    case (state)
        IDLE: begin
            if (en_S1&(~flush) & (src1LeadingZeros_S1<=src2LeadingZeros_S1)&(src2Abs_S1!=32'b0)) begin
                next_state = BUSY;
            end else begin
                next_state = IDLE;
            end
        end
        BUSY: begin
            if ((count > 1)&(~flush)) begin
                next_state = BUSY;
            end else begin
                next_state = IDLE;
            end
        end
        DONE: begin
            next_state = IDLE;
        end
        default: begin
            next_state = IDLE;
        end
    endcase
end
// reg [31:0] dividend; // 被除数寄存器
// reg [31:0] divisor;  // 除数寄存器
// reg [31:0] quotient; // 商寄存器
// reg [31:0] remainder; // 余数寄存器
reg [6:0] count;     // 计数器，用于控制迭代次数
// reg [31:0] result; // 最终结果寄存器

wire [5:0]lensrc2 = 6'd32 - src2LeadingZeros_S1;
reg [2:0]op_S2;

wire [65:0]rmdReg_T;
assign rmdReg_T = {rmdReg[64:32] - divReg[32:0], rmdReg[31:0], 1'b1};
// wire [31:0]RmdReg_T;
// assign RmdReg_T = rmdReg[64:32] - divReg[32:0];
always @(posedge clock ) begin
    if(reset)begin
      count <= 7'd127; // 初始化计数器为63
    end
    if(state == IDLE) begin
      if(en_S1&(~flush) &(src2LeadingZeros_S1 >= src1LeadingZeros_S1)) begin
        if(src2Abs_S1 == 32'b0) begin
          count <= 7'd0; // 除数为0，初始化计数器为127
          rmdReg <= {src1Abs_S1, 33'b0}; // 初始化余数寄存器
          divReg <= 33'b0; // 初始化商寄存器
          op_S2 <= op_S1; // 保存操作码
          res_sign <= resSign_S1;
        end
        else begin
          count <= {1'b0,src2LeadingZeros_S1} - {1'b0, src1LeadingZeros_S1} + {6'b0, 1'b1}; // 初始化计数器为32
          rmdReg <= ({33'b0, src1Abs_S1}<<src1LeadingZeros_S1)<<(lensrc2); // 初始化余数寄存器
          divReg <= {1'b0, src2Abs_S1}; // 初始化除数寄存器
          res_sign <= resSign_S1; // 初始化结果符号
        // 根据src1和src2的符号位设置商寄存器的符
          src1_T <= src1_S1; // 保存src1
          op_S2 <= op_S1; // 保存操作码
        end
      end
      else if(en_S1&(~flush))begin //
        if(src2Abs_S1!=32'b0)begin
          rmdReg <= {src1Abs_S1, 33'b0}; //被除数小，直接赋值
          count <= 7'b0;
          op_S2 <= op_S1; // 保存操作码
          res_sign <= resSign_S1;
        end
        else begin
          count <= 7'd127; // 除数为0，初始化计数器为127
          rmdReg <= 65'b0; // 初始化余数寄存器
          divReg <= 33'b0; // 初始化商寄存器
          op_S2 <= 3'b0; // 清除操作码
          res_sign <= resSign_S1;
        end
      end
      else begin
        count <= 7'd127; // 初始化计数器为63
        rmdReg <= 65'b0; // 初始化余数寄存器
        divReg <= 33'b0; // 初始化商寄存器
        op_S2 <= 3'b0; // 清除操作码
      end
    end else if (state == BUSY) begin
        if (count > 0) begin
            count <= count - 1; // 每个时钟周期递减计数器
            if(rmdReg[64:32] >= divReg[32:0]) begin
                rmdReg <= rmdReg_T[64:0]; // 更新余数寄存器
                // rmdReg <= {RmdReg_T[31:0], rmdReg[31:0], 1'b1}; // 更新余数寄存器
                src1_T <= src1_T;
                res_sign <= res_sign;
                op_S2 <= op_S2; // 保持操作码不变
            end 
            else begin
                rmdReg <= {rmdReg[63:0], 1'b0}; // 更新余数寄存器
                src1_T <= src1_T;
                res_sign <= res_sign;
                op_S2 <= op_S2; // 保持操作码不变
            end
        end 
    end
end
assign ready = (count == 0)&(~flush); // 当计数器为0时，表示完成
assign quotientS2 = rmdReg[31:0]; // 商寄存器的值
assign remainderS2 = rmdReg[64:33]; // 余数寄存器的值

wire [31:0] res_T;
assign res_T = ((op_S2 == 3'b100)|(op_S2 == 3'b110))?quotientS2 : remainderS2; // 根据操作码选择结果
assign res = res_sign ? (~res_T+32'b1) : res_T; // 最终结果为商寄存器的值
assign busy = (state == BUSY); // 当处于BUSY状态时，表示正在计算
endmodule