module encoder_16_4_normal (
    input  logic [15:0] match,       // 16位输入信号
    output logic [ 3:0] match_entry    // 4位输出信号
);

    // 使用case语句实现编码逻辑
    // 这种方式清晰明了，尤其适合独热输入的编码器
    always @(*) begin
        case (match)
            16'h0001: match_entry = 4'd0;   // match[0] 为 1
            16'h0002: match_entry = 4'd1;   // match[1] 为 1
            16'h0004: match_entry = 4'd2;   // match[2] 为 1
            16'h0008: match_entry = 4'd3;   // match[3] 为 1
            16'h0010: match_entry = 4'd4;   // match[4] 为 1
            16'h0020: match_entry = 4'd5;   // match[5] 为 1
            16'h0040: match_entry = 4'd6;   // match[6] 为 1
            16'h0080: match_entry = 4'd7;   // match[7] 为 1
            16'h0100: match_entry = 4'd8;   // match[8] 为 1
            16'h0200: match_entry = 4'd9;   // match[9] 为 1
            16'h0400: match_entry = 4'd10;  // match[10] 为 1
            16'h0800: match_entry = 4'd11;  // match[11] 为 1
            16'h1000: match_entry = 4'd12;  // match[12] 为 1
            16'h2000: match_entry = 4'd13;  // match[13] 为 1
            16'h4000: match_entry = 4'd14;  // match[14] 为 1
            16'h8000: match_entry = 4'd15;  // match[15] 为 1
            default:  match_entry = 4'd0;   // 默认值，处理非独热或全0情况，可以根据需求修改
        endcase
    end

endmodule