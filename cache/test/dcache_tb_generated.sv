`timescale 1ns / 1ps

// 这是测试平台的模板文件
// Python 脚本将读取此文件, 并将生成的激励代码插入到指定位置

module dcache_tb;

  // --- 参数定义 ---
  parameter CLK_PERIOD      = 10;
  
  // --- 精确的指令编码 ---
  localparam CODE_ST_B  = 14'b00000000000001;
  localparam CODE_ST_H  = 14'b00000000000011;
  localparam CODE_ST_W  = 14'b00000000001111;
  localparam CODE_LD_B  = 14'b00000000100000;
  localparam CODE_LD_H  = 14'b00000001100000;
  localparam CODE_LD_W  = 14'b00000111100000;
  // ... (其他参数和信号定义与之前版本完全相同) ...
  logic              clk, rstn;
  logic [13:0]       code;
  logic              valid, flush, commit;
  logic [31:0]       addr, wdata, rdata;
  logic [127:0]      axi_rdata, axi_wdata;
  logic [31:0]       axi_write_addr, axi_read_addr;
  logic              read_willing, write_willing, rdata_valid, miss, enq_ready, handling_cacop;
  logic [7:0]        expected_memory [0:4095];
  logic [31:0]       last_load_addr;
  string             last_load_type;
  logic              refill_enable, replace_enable;
  
  // --- DUT 实例化 (与之前版本相同) ---
  dcache_top dut (
    .clk(clk), .rstn(rstn), .code(code), .valid(valid), .addr(addr),
    .flush(flush), .wdata(wdata), .commit(commit), .llbit_value(1'b0),
    .cacop_code(2'b00), .refill_enable(refill_enable), .replace_enable(replace_enable),
    .axi_rdata(axi_rdata), .rob_idx_in(3'b0), .rob_offset_in(14'b0), .axi_wdata(axi_wdata),
    .rob_idx_lookup(3'b0), .rob_offset_lookup(14'b0), .uncache_load_is_latest(1'b0),
    .axi_write_addr(axi_write_addr), .axi_read_addr(axi_read_addr),
    .rdata(rdata), .read_willing(read_willing), .write_willing(write_willing),
    .rdata_valid(rdata_valid), .miss(miss), .enq_ready(enq_ready),
    .handling_cacop(handling_cacop), .replay_uncache_load()
  );

  // --- 时钟和复位生成 (与之前版本相同) ---
  initial begin clk = 0; forever #(CLK_PERIOD / 2) clk = ~clk; end
  initial begin
    rstn = 1'b0; valid = 1'b0; commit = 1'b0; flush = 1'b0;
    repeat (5) @(posedge clk);
    rstn = 1'b1; @(posedge clk);
    $display("复位结束，开始执行内置激励...");
    run_test();
  end

  // --- 激励驱动任务 (核心变化点) ---
  task run_test();
    //
        // --- 由Python自动生成的激励序列开始 ---

    // Transaction 1: LD.W
    @(posedge clk);
    while (miss) begin
        @(posedge clk);
    end
    $display("[%0t] 驱动 LD.W: 地址=0x00000770", $time);
    code <= CODE_LD_W;
    addr <= 32'h00000770;
    last_load_addr <= 32'h00000770;
    last_load_type <= "LD.W";
    valid <= 1'b1;
    commit <= 1'b1;
    @(posedge clk);
    valid <= 1'b0;
    commit <= 1'b0;

    // Transaction 2: LD.B
    @(posedge clk);
    while (miss) begin
        @(posedge clk);
    end
    $display("[%0t] 驱动 LD.B: 地址=0x0000088f", $time);
    code <= CODE_LD_B;
    addr <= 32'h0000088f;
    last_load_addr <= 32'h0000088f;
    last_load_type <= "LD.B";
    valid <= 1'b1;
    commit <= 1'b1;
    @(posedge clk);
    valid <= 1'b0;
    commit <= 1'b0;

    // Transaction 3: ST.H
    @(posedge clk);
    while (miss) begin
        @(posedge clk);
    end
    $display("[%0t] 驱动 ST.H: 地址=0x000004bc, 数据=0xd11885ef", $time);
    code <= CODE_ST_H;
    addr <= 32'h000004bc;
    wdata <= 32'hd11885ef;
    expected_memory[32'h000004bc]   = 8'hef;
    expected_memory[32'h000004bd] = 8'h85;
    valid <= 1'b1;
    commit <= 1'b1;
    @(posedge clk);
    valid <= 1'b0;
    commit <= 1'b0;

    // Transaction 4: LD.B
    @(posedge clk);
    while (miss) begin
        @(posedge clk);
    end
    $display("[%0t] 驱动 LD.B: 地址=0x00000750", $time);
    code <= CODE_LD_B;
    addr <= 32'h00000750;
    last_load_addr <= 32'h00000750;
    last_load_type <= "LD.B";
    valid <= 1'b1;
    commit <= 1'b1;
    @(posedge clk);
    valid <= 1'b0;
    commit <= 1'b0;

    // Transaction 5: ST.B
    @(posedge clk);
    while (miss) begin
        @(posedge clk);
    end
    $display("[%0t] 驱动 ST.B: 地址=0x00000ace, 数据=0xce6949e9", $time);
    code <= CODE_ST_B;
    addr <= 32'h00000ace;
    wdata <= 32'hce6949e9;
    expected_memory[32'h00000ace] = 8'he9;
    valid <= 1'b1;
    commit <= 1'b1;
    @(posedge clk);
    valid <= 1'b0;
    commit <= 1'b0;

    // Transaction 6: ST.B
    @(posedge clk);
    while (miss) begin
        @(posedge clk);
    end
    $display("[%0t] 驱动 ST.B: 地址=0x000008b1, 数据=0x89e2c406", $time);
    code <= CODE_ST_B;
    addr <= 32'h000008b1;
    wdata <= 32'h89e2c406;
    expected_memory[32'h000008b1] = 8'h06;
    valid <= 1'b1;
    commit <= 1'b1;
    @(posedge clk);
    valid <= 1'b0;
    commit <= 1'b0;

    // Transaction 7: LD.H
    @(posedge clk);
    while (miss) begin
        @(posedge clk);
    end
    $display("[%0t] 驱动 LD.H: 地址=0x000007d6", $time);
    code <= CODE_LD_H;
    addr <= 32'h000007d6;
    last_load_addr <= 32'h000007d6;
    last_load_type <= "LD.H";
    valid <= 1'b1;
    commit <= 1'b1;
    @(posedge clk);
    valid <= 1'b0;
    commit <= 1'b0;

    // Transaction 8: ST.B
    @(posedge clk);
    while (miss) begin
        @(posedge clk);
    end
    $display("[%0t] 驱动 ST.B: 地址=0x000009ee, 数据=0x004b4b90", $time);
    code <= CODE_ST_B;
    addr <= 32'h000009ee;
    wdata <= 32'h004b4b90;
    expected_memory[32'h000009ee] = 8'h90;
    valid <= 1'b1;
    commit <= 1'b1;
    @(posedge clk);
    valid <= 1'b0;
    commit <= 1'b0;

    // Transaction 9: ST.W
    @(posedge clk);
    while (miss) begin
        @(posedge clk);
    end
    $display("[%0t] 驱动 ST.W: 地址=0x000007f0, 数据=0x5a2d8352", $time);
    code <= CODE_ST_W;
    addr <= 32'h000007f0;
    wdata <= 32'h5a2d8352;
    expected_memory[32'h000007f0]   = 8'h52;
    expected_memory[32'h000007f1] = 8'h83;
    expected_memory[32'h000007f2] = 8'h2d;
    expected_memory[32'h000007f3] = 8'h5a;
    valid <= 1'b1;
    commit <= 1'b1;
    @(posedge clk);
    valid <= 1'b0;
    commit <= 1'b0;

    // Transaction 10: LD.B
    @(posedge clk);
    while (miss) begin
        @(posedge clk);
    end
    $display("[%0t] 驱动 LD.B: 地址=0x000001ae", $time);
    code <= CODE_LD_B;
    addr <= 32'h000001ae;
    last_load_addr <= 32'h000001ae;
    last_load_type <= "LD.B";
    valid <= 1'b1;
    commit <= 1'b1;
    @(posedge clk);
    valid <= 1'b0;
    commit <= 1'b0;

    // Transaction 11: ST.B
    @(posedge clk);
    while (miss) begin
        @(posedge clk);
    end
    $display("[%0t] 驱动 ST.B: 地址=0x000009a1, 数据=0x2e4f729a", $time);
    code <= CODE_ST_B;
    addr <= 32'h000009a1;
    wdata <= 32'h2e4f729a;
    expected_memory[32'h000009a1] = 8'h9a;
    valid <= 1'b1;
    commit <= 1'b1;
    @(posedge clk);
    valid <= 1'b0;
    commit <= 1'b0;

    // Transaction 12: ST.H
    @(posedge clk);
    while (miss) begin
        @(posedge clk);
    end
    $display("[%0t] 驱动 ST.H: 地址=0x00000840, 数据=0x919c28d5", $time);
    code <= CODE_ST_H;
    addr <= 32'h00000840;
    wdata <= 32'h919c28d5;
    expected_memory[32'h00000840]   = 8'hd5;
    expected_memory[32'h00000841] = 8'h28;
    valid <= 1'b1;
    commit <= 1'b1;
    @(posedge clk);
    valid <= 1'b0;
    commit <= 1'b0;

    // Transaction 13: ST.W
    @(posedge clk);
    while (miss) begin
        @(posedge clk);
    end
    $display("[%0t] 驱动 ST.W: 地址=0x00000ca0, 数据=0xe804c6b7", $time);
    code <= CODE_ST_W;
    addr <= 32'h00000ca0;
    wdata <= 32'he804c6b7;
    expected_memory[32'h00000ca0]   = 8'hb7;
    expected_memory[32'h00000ca1] = 8'hc6;
    expected_memory[32'h00000ca2] = 8'h04;
    expected_memory[32'h00000ca3] = 8'he8;
    valid <= 1'b1;
    commit <= 1'b1;
    @(posedge clk);
    valid <= 1'b0;
    commit <= 1'b0;

    // Transaction 14: ST.H
    @(posedge clk);
    while (miss) begin
        @(posedge clk);
    end
    $display("[%0t] 驱动 ST.H: 地址=0x0000025a, 数据=0xa4669dd0", $time);
    code <= CODE_ST_H;
    addr <= 32'h0000025a;
    wdata <= 32'ha4669dd0;
    expected_memory[32'h0000025a]   = 8'hd0;
    expected_memory[32'h0000025b] = 8'h9d;
    valid <= 1'b1;
    commit <= 1'b1;
    @(posedge clk);
    valid <= 1'b0;
    commit <= 1'b0;

    // Transaction 15: LD.W
    @(posedge clk);
    while (miss) begin
        @(posedge clk);
    end
    $display("[%0t] 驱动 LD.W: 地址=0x00000f48", $time);
    code <= CODE_LD_W;
    addr <= 32'h00000f48;
    last_load_addr <= 32'h00000f48;
    last_load_type <= "LD.W";
    valid <= 1'b1;
    commit <= 1'b1;
    @(posedge clk);
    valid <= 1'b0;
    commit <= 1'b0;

    // Transaction 16: LD.B
    @(posedge clk);
    while (miss) begin
        @(posedge clk);
    end
    $display("[%0t] 驱动 LD.B: 地址=0x00000405", $time);
    code <= CODE_LD_B;
    addr <= 32'h00000405;
    last_load_addr <= 32'h00000405;
    last_load_type <= "LD.B";
    valid <= 1'b1;
    commit <= 1'b1;
    @(posedge clk);
    valid <= 1'b0;
    commit <= 1'b0;

    // Transaction 17: LD.H
    @(posedge clk);
    while (miss) begin
        @(posedge clk);
    end
    $display("[%0t] 驱动 LD.H: 地址=0x000002b2", $time);
    code <= CODE_LD_H;
    addr <= 32'h000002b2;
    last_load_addr <= 32'h000002b2;
    last_load_type <= "LD.H";
    valid <= 1'b1;
    commit <= 1'b1;
    @(posedge clk);
    valid <= 1'b0;
    commit <= 1'b0;

    // Transaction 18: LD.B
    @(posedge clk);
    while (miss) begin
        @(posedge clk);
    end
    $display("[%0t] 驱动 LD.B: 地址=0x00000bcc", $time);
    code <= CODE_LD_B;
    addr <= 32'h00000bcc;
    last_load_addr <= 32'h00000bcc;
    last_load_type <= "LD.B";
    valid <= 1'b1;
    commit <= 1'b1;
    @(posedge clk);
    valid <= 1'b0;
    commit <= 1'b0;

    // Transaction 19: LD.H
    @(posedge clk);
    while (miss) begin
        @(posedge clk);
    end
    $display("[%0t] 驱动 LD.H: 地址=0x000004c2", $time);
    code <= CODE_LD_H;
    addr <= 32'h000004c2;
    last_load_addr <= 32'h000004c2;
    last_load_type <= "LD.H";
    valid <= 1'b1;
    commit <= 1'b1;
    @(posedge clk);
    valid <= 1'b0;
    commit <= 1'b0;

    // Transaction 20: LD.H
    @(posedge clk);
    while (miss) begin
        @(posedge clk);
    end
    $display("[%0t] 驱动 LD.H: 地址=0x000006a6", $time);
    code <= CODE_LD_H;
    addr <= 32'h000006a6;
    last_load_addr <= 32'h000006a6;
    last_load_type <= "LD.H";
    valid <= 1'b1;
    commit <= 1'b1;
    @(posedge clk);
    valid <= 1'b0;
    commit <= 1'b0;

    // --- 自动生成的激励序列结束 ---

    // Python脚本会把所有生成的SystemVerilog激励代码替换到这里。
    //

    // 等待最后的指令完成
    repeat(50) @(posedge clk);
    $display("所有内置激励已执行完毕，测试结束。");
    $finish;
  endtask

  // --- 结果检查器与AXI从机模型 (与之前版本完全相同) ---
  // (此处省略了结果检查器和AXI从机模型的代码，它们和上一版完全一样)
  logic check_passed;
  logic [31:0] expected_data;
  always @(*) begin
    case(last_load_type)
        "LD.W": expected_data = {expected_memory[last_load_addr+3], expected_memory[last_load_addr+2], expected_memory[last_load_addr+1], expected_memory[last_load_addr]};
        "LD.H": expected_data[15:0] = {expected_memory[last_load_addr+1], expected_memory[last_load_addr]};
        "LD.B": expected_data[7:0] = expected_memory[last_load_addr];
      endcase
      case(last_load_type)
        "LD.W": if(rdata != expected_data) check_passed = 1'b0;
                else check_passed = 1'b1; // 默认假设检查通过
        "LD.H": if(rdata[15:0] != expected_data[15:0]) check_passed = 1'b0;
                else check_passed = 1'b1; // 默认假设检查通过
        "LD.B": if(rdata[7:0] != expected_data[7:0]) check_passed = 1'b0;
                else check_passed = 1'b1; // 默认假设检查通过
        default: check_passed = 1'b1; // 对于未知类型，默认
      endcase
  end
  always @(posedge clk) begin
    if (!check_passed & rdata_valid) begin
      $error("数据不匹配! 类型:%s 地址:%h, 得到:%h, 期望:%h", last_load_type, last_load_addr, rdata, expected_data);
      $finish;
    end
    else $display("[%0t] 结果正确: %s 地址=%h, 读出数据=%h", $time, last_load_type, last_load_addr, rdata);
  end
  // 使用 SystemVerilog 的 fork...join 实现并行执行
// =================================================================
// 仿真内存模型 (Simulation Memory Model)
// 使用两个独立的状态机来处理读和写请求
// =================================================================

// --- 状态定义 ---
// 读状态机
localparam READ_IDLE  = 2'b00;
localparam READ_DELAY = 2'b01;
localparam READ_EXEC  = 2'b10;

// 写状态机
localparam WRITE_IDLE  = 2'b00;
localparam WRITE_DELAY = 2'b01;
localparam WRITE_EXEC  = 2'b10;

// --- 状态寄存器 ---
reg [1:0] read_state, next_read_state;
reg [1:0] write_state, next_write_state;
logic [3:0] read_delay_counter; // 用于延迟的计数器
logic [3:0] write_delay_counter; // 用于延迟的计数器

// --- 用于暂存请求的地址和数据 ---
// 当请求被锁存后，即使外部输入变化，我们也能处理正确的地址/数据
reg [$bits(axi_read_addr)-1:0] saved_read_addr;
reg [$bits(axi_write_addr)-1:0] saved_write_addr;
reg [$bits(axi_wdata)-1:0]      saved_wdata;


// =================================================================
// 线程1: 读请求处理状态机 (Thread 1: Read Request FSM)
// =================================================================
always @(posedge clk) begin
    if (!rstn) begin
        read_state <= READ_IDLE;
    end else begin
        read_state <= next_read_state;
    end
    if (!rstn) read_delay_counter <= 0;
    else if (read_state == READ_DELAY) read_delay_counter <= read_delay_counter + 1;
    else read_delay_counter <= 0; // 重置计数器

    if (!rstn) write_delay_counter <= 0;
    else if (write_state == WRITE_DELAY) write_delay_counter <= write_delay_counter + 1;
    else write_delay_counter <= 0; // 重置计数器
end

always @(*) begin
    case (read_state)
      READ_IDLE: begin
        refill_enable = 1'b0; // 确保在IDLE状态时不启用refill
        if (axi_read_addr != 0 && read_willing) next_read_state = READ_DELAY;
        else next_read_state = READ_IDLE; // 如果没有请求，保持在IDLE状态
      end
      READ_DELAY: begin
        // 等待一个周期
        refill_enable = 1'b0;
        if (read_delay_counter[3]) next_read_state = READ_EXEC;
        else next_read_state = READ_DELAY; // 如果计数器未满，保持在DELAY状态
      end
      READ_EXEC: begin
        // 执行读操作，并准备好信号
        refill_enable = 1'b1; // 在这个周期将 refill_enable 置高
        next_read_state = READ_IDLE; // 下一拍回到IDLE，refill_enable会自动变低
      end
      default: begin
        next_read_state = READ_IDLE;
        refill_enable = 1'b0; // 默认状态下不启用refill
      end
    endcase
end

// 读操作的时序逻辑部分（锁存地址和准备数据）
always @(posedge clk) begin
    // 在IDLE状态检测到请求时，锁存当前的地址
    if (read_state == READ_IDLE && (axi_read_addr != 0 && read_willing)) begin
        saved_read_addr <= axi_read_addr;
    end

    // 在EXEC状态的前一个周期（DELAY状态），就可以准备好数据
    // 或者直接在EXEC状态的周期赋值，取决于你的时序要求
    // 这里我们在EXEC状态的当周期赋值
    if (read_state == READ_EXEC) begin
        for(int i=0; i<16; i++) begin
            axi_rdata[i*8 +: 8] <= expected_memory[saved_read_addr + i];
        end
    end
end


// =================================================================
// 线程2: 写请求处理状态机 (Thread 2: Write Request FSM)
// =================================================================
always @(posedge clk) begin
    if (!rstn) begin
        write_state <= WRITE_IDLE;
    end else begin
        write_state <= next_write_state;
    end
end

always @(*) begin
    // 默认值
    next_write_state = write_state;
    replace_enable = 1'b0;

    case (write_state)
        WRITE_IDLE: begin
          replace_enable = 1'b0; // 确保在IDLE状态时不启用replace
          if (axi_write_addr != 0 && write_willing) next_write_state = WRITE_DELAY;
          else next_write_state = WRITE_IDLE; // 如果没有请求，保持在IDLE状态
        end
        WRITE_DELAY: begin
            replace_enable = 1'b0; // 在DELAY状态不启用replace
            if (write_delay_counter[3]) begin
                // 如果计数器满了，进入EXEC状态
                next_write_state = WRITE_EXEC;
            end else begin
                // 否则保持在DELAY状态
                next_write_state = WRITE_DELAY;
            end
        end
        WRITE_EXEC: begin
            // 执行写操作，并准备好信号
            replace_enable = 1'b1; // 在这个周期将 replace_enable 置高
            next_write_state = WRITE_IDLE; // 下一拍回到IDLE，replace_enable会自动变低
        end
        default: begin
          replace_enable = 1'b0; // 默认状态下不启用replace
          next_write_state = WRITE_IDLE;
        end
    endcase
end

// 写操作的时序逻辑部分（锁存地址/数据和执行写）
always @(posedge clk) begin
    // 在IDLE状态检测到请求时，锁存当前的地址和数据
    if (write_state == WRITE_IDLE && (axi_write_addr != 0 && write_willing)) begin
        saved_write_addr <= axi_write_addr;
        saved_wdata      <= axi_wdata;
    end

    // 在EXEC状态，将锁存的数据写入内存
    if (write_state == WRITE_EXEC) begin
        for(int i=0; i<16; i++) begin
            expected_memory[saved_write_addr + i] <= saved_wdata[i*8 +: 8];
        end
    end
end

endmodule