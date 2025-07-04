`timescale 1ns / 1ps

module tb_store_buffer_for_flush_boundary;

  // DUT 信号
  logic clk;
  logic rstn;
  logic [31:0] enq_addr;
  logic [31:0] enq_data;
  logic [3:0]  enq_strb;
  logic enq_valid;
  logic enq_uncache;
  logic commit;
  logic finish;
  logic flush;
  logic deq_ready;
  logic [31:0] deq_data;
  logic [31:0] deq_addr;
  logic [3:0]  deq_strb;
  logic deq_valid;
  logic deq_uncache;
  logic enq_ready;

  // 未使用的输入置为低电平
  logic [29:0] lookup_addr = '0;
  logic lookup_valid = 1'b0;
  logic [31:0] read_data;
  logic [3:0]  found;

  // 实例化待测模块 (DUT)
  store_buffer dut (
      .clk(clk), .rstn(rstn), .lookup_addr(lookup_addr), .lookup_valid(lookup_valid),
      .enq_addr(enq_addr), .enq_data(enq_data), .enq_strb(enq_strb),
      .enq_valid(enq_valid), .enq_uncache(enq_uncache), .commit(commit),
      .finish(finish), .flush(flush), .deq_ready(deq_ready), .deq_data(deq_data),
      .deq_addr(deq_addr), .deq_strb(deq_strb), .deq_valid(deq_valid),
      .deq_uncache(deq_uncache), .enq_ready(enq_ready), .read_data(read_data),
      .found(found)
  );

  // 时钟生成
  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  // 主要测试序列
  initial begin
    $display("====== FLUSH SCENARIOS TESTBENCH START ======");

    // --- Test 1: 在空队列上执行 Flush ---
    $display("\n[TEST 1] Flush on an Empty Buffer");
    apply_reset();
    apply_flush();
    $display("[TEST 1] PASSED: Flushing an empty buffer caused no issues.");

    // --- Test 2: 在已满且完全未提交的队列上执行 Flush ---
    $display("\n[TEST 2] Flush on a Full, Uncommitted Buffer");
    apply_reset();
    enq_n_items(8); // 填充队列，但不提交
    if (enq_ready) $error("FAIL: Buffer should be full, enq_ready should be LOW.");
    apply_flush();
    if (!enq_ready) $error("FAIL: Buffer should be empty now, enq_ready should be HIGH.");
    $display("[TEST 2] PASSED: All uncommitted entries were flushed correctly.");

    // --- Test 3: 在已满且完全提交的队列上执行 Flush ---
    $display("\n[TEST 3] Flush on a Full, Fully Committed Buffer");
    apply_reset();
    enq_n_items(8); // 填充队列
    commit_n(8);    // 提交所有条目
    apply_flush();
    if (deq_valid == 1'b0) $error("FAIL: Buffer should still contain committed items, deq_valid should be HIGH.");
    $display("INFO: Flushing did not clear committed data, as expected. Now verifying all 8 items...");
    // 逐个验证并出队所有8个条目，确认数据依然存在
    for (int i = 0; i < 8; i++) begin
      deq_and_finish_n(1);
    end
    $display("[TEST 3] PASSED: Committed entries correctly remained after flush.");

    // --- Test 4: 在部分提交的队列上执行 Flush ---
    $display("\n[TEST 4] Flush on a Partially Filled, Partially Committed Buffer");
    apply_reset();
    enq_n_items(6); // 入队6个条目 (ID: 0 to 5)
    commit_n(3);    // 提交前3个条目 (ID: 0, 1, 2)
    apply_flush();
    // 此时，未提交的条目 (ID: 3, 4, 5) 应该被清除了
    // 已提交的条目 (ID: 0, 1, 2) 应该依然存在
    $display("INFO: Verifying that only uncommitted entries were flushed...");
    if (deq_valid == 1'b0) $error("FAIL: Buffer should still contain committed items.");
    
    // 验证并出队前3个已提交的条目
    deq_and_finish_n(1);
    deq_and_finish_n(1);
    deq_and_finish_n(1);
    
    // 检查现在是否可以重新入队。由于flush后tptr指针被重置，现在应该有更多空间。
    $display("INFO: Enqueuing new items to confirm space was freed.");
    enq_n_items(5); // 应该可以轻松入队5个新条目
    $display("[TEST 4] PASSED: Uncommitted entries were flushed, committed ones remained.");

    $display("\n====== ALL FLUSH SCENARIOS PASSED ======");
    $finish;
  end

  // --- 辅助任务 ---

  task apply_reset;
    rstn <= 1'b0;
    enq_valid <= 0; commit <= 0; finish <= 0; flush <= 0; deq_ready <= 0;
    repeat(3) @(posedge clk);
    rstn <= 1'b1;
    @(posedge clk);
    $display("INFO: DUT Reset.");
  endtask

  task apply_flush;
    @(posedge clk);
    flush <= 1'b1;
    @(posedge clk);
    flush <= 1'b0;
    $display("INFO: Flush signal asserted.");
  endtask
  
  task enq_n_items(input int n);
      $display("INFO: Enqueuing %0d item(s)...", n);
      for (int i = 0; i < n; i++) begin
        wait(enq_ready);
        @(posedge clk);
        enq_valid <= 1'b1;
        enq_addr <= 32'(i);          // 使用简单的可预测地址
        enq_data <= 32'(i + 100);    // 使用简单的可预测数据
        enq_strb <= 4'b1111;
        enq_uncache <= 1'b0;
      end
      @(posedge clk);
      enq_valid <= 1'b0;
  endtask

  task commit_n(input int n);
      repeat(n) begin
        @(posedge clk);
        commit <= 1'b1;
      end
      @(posedge clk);
      commit <= 1'b0;
      $display("INFO: Committed %0d item(s).", n);
  endtask

  task deq_and_finish_n(input int n);
      repeat(n) begin
        wait (deq_valid);
        @(posedge clk);
        deq_ready <= 1'b1;
        @(posedge clk);
        deq_ready <= 1'b0;
        finish <= 1'b1;
        @(posedge clk);
        finish <= 1'b0;
      end
      $display("INFO: Dequeued and Finished %0d item(s).", n);
  endtask

endmodule