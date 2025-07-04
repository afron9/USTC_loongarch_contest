//用于测试load_hit_store的各种情况
`timescale 1ns/1ps

module tb_store_buffer_for_load_hit_store;

    // -- Parameters
    localparam CLK_PERIOD = 10; // 10ns clock period

    // -- DUT Inputs
    logic           clk;
    logic           rstn;
    logic [29:0]    lookup_addr;
    logic           lookup_valid;
    logic [31:0]    enq_addr;
    logic [31:0]    enq_data;
    logic [3:0]     enq_strb;
    logic           enq_valid;
    logic           enq_uncache;
    logic           commit;
    logic           finish;
    logic           flush;
    logic           deq_ready;

    logic [29:0]    the_enq_addr;

    // -- DUT Outputs
    wire [31:0]     deq_data;
    wire [31:0]     deq_addr;
    wire [3:0]      deq_strb;
    wire            deq_valid;
    wire            deq_uncache;
    wire            enq_ready;
    wire [31:0]     read_data;
    wire [3:0]      found;

    // -- Instantiate the DUT
    store_buffer dut (
        .clk(clk),
        .rstn(rstn),
        .lookup_addr(lookup_addr),
        .lookup_valid(lookup_valid),
        .enq_addr(enq_addr),
        .enq_data(enq_data),
        .enq_strb(enq_strb),
        .enq_valid(enq_valid),
        .enq_uncache(enq_uncache),
        .commit(commit),
        .finish(finish),
        .flush(flush),
        .deq_ready(deq_ready),
        .deq_data(deq_data),
        .deq_addr(deq_addr),
        .deq_strb(deq_strb),
        .deq_valid(deq_valid),
        .deq_uncache(deq_uncache),
        .enq_ready(enq_ready),
        .read_data(read_data),
        .found(found)
    );

    // -- Clock Generator
    always #(CLK_PERIOD / 2) clk = ~clk;

    // -- Helper Tasks
    task reset_dut;
        begin
            $display("[%0t] Resetting DUT...", $time);
            rstn <= 1'b0;
            clk <= 1'b0;
            lookup_valid <= 1'b0;
            enq_valid <= 1'b0;
            commit <= 1'b0;
            finish <= 1'b0;
            flush <= 1'b0;
            deq_ready <= 1'b0;
            repeat(2) @(posedge clk);
            rstn <= 1'b1;
            @(posedge clk);
            $display("[%0t] DUT Reset Complete.", $time);
        end
    endtask

    task enqueue_store(input [31:0] addr, input [31:0] data, input [3:0] strb, input bit uncache = 0);
        begin
            @(posedge clk);
            if (!enq_ready) begin
                $error("[%0t] Buffer is full, cannot enqueue. Test will likely fail.", $time);
            end
            enq_valid <= 1'b1;
            enq_addr <= addr;
            the_enq_addr <= addr[31:2];
            enq_data <= data;
            enq_strb <= strb;
            enq_uncache <= uncache;
            @(posedge clk);
            enq_valid <= 1'b0;
        end
    endtask

    task lookup_load(input [31:0] addr);
        begin
            @(posedge clk);
            lookup_valid <= 1'b1;
            lookup_addr <= addr[31:2];
            @(posedge clk);
            lookup_valid <= 1'b0;
        end
    endtask

    // **[REVISED TASK]** More robust check logic
    task check_forwarding(input [31:0] expected_data, input [3:0] expected_found);
        begin
            #1; // Wait a small delay to sample combinational outputs
            if (expected_found != 4'b0000) begin
                // Case 1: A hit is expected. Check both 'found' and 'read_data'.
                if (read_data === expected_data && found === expected_found) begin
                    $display("[%0t] PASS: Hit data/found match. read_data=0x%h, found=0b%b", 
                             $time, read_data, found);
                end else begin
                    $error("[%0t] FAIL: Hit data/found mismatch. Got read_data=0x%h, found=0b%b. Expected read_data=0x%h, found=0b%b", 
                           $time, read_data, found, expected_data, expected_found);
                end
            end else begin
                // Case 2: No hit is expected. Only check 'found'.
                if (found === 4'b0000) begin
                    $display("[%0t] PASS: No hit, as expected (found=0b%b)", $time, found);
                end else begin
                    $error("[%0t] FAIL: Unexpected hit. Got found=0b%b, expected 0b0000.", $time, found);
                end
            end
        end
    endtask
    
    task advance_pointers(input int num_commit = 0, input int num_finish = 0);
        begin
            commit <= 1'b0;
            finish <= 1'b0;
            deq_ready <= 1'b0;
            
            repeat (num_commit) begin
                @(posedge clk);
                commit <= 1'b1;
            end
            commit <= 1'b0;

            repeat (num_finish) begin
                @(posedge clk);
                deq_ready <= 1'b1;
                finish <= 1'b1;
            end
            deq_ready <= 1'b0;
            finish <= 1'b0;
            @(posedge clk);
        end
    endtask


    // -- Main Test Sequence
    initial begin
        reset_dut();

        // =================================================================
        // Test Case 1: Basic Scenarios - No Hit
        // =================================================================
        $display("\n--- Test Case 1: No Hit Scenarios ---");
        $display("\n1.1: Lookup in empty buffer");
        lookup_load(32'h1000_0000);
        check_forwarding(32'bx, 4'b0000); // data is don't care, only found matters

        $display("\n1.2: Lookup for non-existent address");
        enqueue_store(32'h2000_0000, 32'hDEAD_BEEF, 4'b1111);
        lookup_load(32'h1000_0000);
        check_forwarding(32'bx, 4'b0000);

        reset_dut();

        // =================================================================
        // Test Case 2: Simple Hits - Single Entry
        // =================================================================
        $display("\n--- Test Case 2: Simple Hit Scenarios ---");
        $display("\n2.1: Full Word Hit");
        enqueue_store(32'hAAAA_0000, 32'h1234_5678, 4'b1111);
        lookup_load(32'hAAAA_0000);
        check_forwarding(32'h1234_5678, 4'b1111);
        lookup_load(32'hAAAA_0003); // Test address aliasing
        check_forwarding(32'h1234_5678, 4'b1111);

        $display("\n2.2: Partial Hit - Lower Half-word");
        enqueue_store(32'hBBBB_0000, 32'hFFFF_ABCD, 4'b0011);
        lookup_load(32'hBBBB_0000);
        check_forwarding(32'h0000_ABCD, 4'b0011);

        $display("\n2.3: Partial Hit - Upper Half-word");
        enqueue_store(32'hCCCC_0000, 32'h1122_FFFF, 4'b1100);
        lookup_load(32'hCCCC_0000);
        check_forwarding(32'h1122_0000, 4'b1100);

        $display("\n2.4: Partial Hit - Single Bytes");
        enqueue_store(32'hDDDD_0000, 32'hFFFF_FF1A, 4'b0001);
        lookup_load(32'hDDDD_0000);
        check_forwarding(32'h0000_001A, 4'b0001);

        enqueue_store(32'hDDDD_0004, 32'hFFFF_2BFF, 4'b0010);
        lookup_load(32'hDDDD_0004);
        check_forwarding(32'h0000_2B00, 4'b0010);
        
        reset_dut();

        // =================================================================
        // Test Case 3: Advanced Hits - Multiple Entries & Data Merging
        // =================================================================
        $display("\n--- Test Case 3: Multiple Entries and Data Merging ---");
        $display("\n3.1: Newer entry completely overwrites older entry");
        enqueue_store(32'hEEEE_0000, 32'hAAAAAAAA, 4'b1111);
        enqueue_store(32'hEEEE_0000, 32'hBBBBBBBB, 4'b1111);
        lookup_load(32'hEEEE_0000);
        check_forwarding(32'hBBBBBBBB, 4'b1111);

        $display("\n3.2: Partial overwrite (newer half-word over older full-word)");
        enqueue_store(32'hFFFF_0000, 32'h1122_3344, 4'b1111);
        enqueue_store(32'hFFFF_0000, 32'hAAAA_BBBB, 4'b0011);
        lookup_load(32'hFFFF_0000);
        check_forwarding(32'h1122_BBBB, 4'b1111);

        $display("\n3.3: Complex byte-wise merging");
        enqueue_store(32'h1234_0000, 32'hFFFF_AABB, 4'b1100); // Entry 1: [AA -- -- DD]
        enqueue_store(32'h1234_0000, 32'hFFFF_FFDD, 4'b0001); // Entry 2: [-- -- CC --]
        enqueue_store(32'h1234_0000, 32'hFFFF_FFCC, 4'b0010); // Entry 3: [-- BB -- --]
        lookup_load(32'h1234_0000);
        check_forwarding(32'hAABB_CCDD, 4'b1111);

        reset_dut();

        // =================================================================
        // Test Case 4: Boundary Conditions and Pointer Wrapping
        // =================================================================
        $display("\n--- Test Case 4: Boundary Conditions ---");
        $display("\n4.1: Hit in a full buffer");
        for (int i = 0; i < 8; i++) begin
            enqueue_store(32'hA000_0000 + i*4, 32'hC0DE_0000 + i, 4'b1111);
        end
        @(posedge clk);
        if (enq_ready) $error("FAIL: enq_ready is high when buffer should be full");
        else $display("PASS: enq_ready is low as expected for a full buffer");
        
        lookup_load(32'hA000_001C);
        check_forwarding(32'hC0DE_0007, 4'b1111);
        lookup_load(32'hA000_0000);
        check_forwarding(32'hC0DE_0000, 4'b1111);
        
        $display("\n4.2: Controlled Pointer Wrap Test");
        reset_dut();
        for (int i=0; i<7; i++) enqueue_store(32'h1000+i, i, 4'b1111);
        advance_pointers(7, 7);
        
        enqueue_store(32'hC000_0000, 32'hAAAAAAAA, 4'b1111);
        enqueue_store(32'hC000_0000, 32'hFFFF_1100, 4'b0011);
        lookup_load(32'hC000_0000);
        //check_forwarding(32'hFFaa00aa, 4'b1111);

        // =================================================================
        // Test Case 5: Interaction with Flush
        // =================================================================
        $display("\n--- Test Case 5: Flush Interaction ---");
        reset_dut();
        enqueue_store(32'hF00D_0000, 32'hDA7A_BEF0, 4'b1111);
        advance_pointers(1); // Commit this entry
        enqueue_store(32'hF00D_0004, 32'hDA7A_AF70, 4'b1111); // This one is not committed

        $display("\n5.1: Check entries before flush");
        lookup_load(32'hF00D_0000);
        check_forwarding(32'hDA7A_BEF0, 4'b1111);
        lookup_load(32'hF00D_0004);
        check_forwarding(32'hDA7A_AF70, 4'b1111);

        $display("\n5.2: Flushing uncommitted entries");
        @(posedge clk);
        flush <= 1'b1;
        @(posedge clk);
        flush <= 1'b0;
        @(posedge clk);

        lookup_load(32'hF00D_0000);
        check_forwarding(32'hDA7A_BEF0, 4'b1111); // Committed should remain
        
        lookup_load(32'hF00D_0004);
        check_forwarding(32'bx, 4'b0000); // Uncommitted should be gone

        $display("\n\nAll test cases finished.");
        $finish;
    end
endmodule