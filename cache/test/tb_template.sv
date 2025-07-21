`timescale 1ns / 1ps
`define LD_W 2'b01
`define LD_H 2'b10
`define LD_B 2'b11

// This is the template file for the testbench.
// The Python script will read this file and insert the generated stimulus code at the specified location.

module dcache_tb;

  // --- Parameter Definitions ---
  parameter CLK_PERIOD      = 10;
  
  // --- Precise Instruction Encodings ---
  localparam CODE_ST_B  = 14'b00000000000001;
  localparam CODE_ST_H  = 14'b00000000000011;
  localparam CODE_ST_W  = 14'b00000000001111;
  localparam CODE_LD_B  = 14'b00000000100000;
  localparam CODE_LD_H  = 14'b00000001100000;
  localparam CODE_LD_W  = 14'b00000111100000;
  // ... (Other parameters and signal definitions are identical to the previous version) ...
  logic           clk, rstn;
  logic [13:0]    code;
  logic           valid, flush, commit;
  logic [31:0]    addr, wdata, rdata;
  logic [127:0]   axi_rdata, axi_wdata;
  logic [31:0]    axi_write_addr, axi_read_addr;
  logic           read_willing, write_willing, rdata_valid, miss, enq_ready, handling_cacop;
  logic [7:0]     expected_memory [0:4095];
  logic [31:0]    last_load_addr;
  logic [3:0]     last_load_type;
  logic           refill_enable, replace_enable;
  logic           finish_sb;
  
  // --- DUT Instantiation (Same as previous version) ---
  dcache_top dut (
    .clk(clk), .rstn(rstn), .code(code), .valid(valid), .addr(addr),
    .flush(flush), .wdata(wdata), .commit(commit), .llbit_value(1'b0),
    .cacop_code(2'b00), .refill_enable(refill_enable), .replace_enable(replace_enable),
    .axi_rdata(axi_rdata), .rob_idx_in(3'b0), .rob_offset_in(14'b0), .axi_wdata(axi_wdata),
    .rob_idx_lookup(3'b0), .rob_offset_lookup(14'b0), .uncache_load_is_latest(1'b0),
    .axi_write_addr(axi_write_addr), .axi_read_addr(axi_read_addr),
    .rdata(rdata), .read_willing(read_willing), .write_willing(write_willing),
    .rdata_valid(rdata_valid), .miss(miss), .enq_ready(enq_ready),
    .handling_cacop(handling_cacop), .replay_uncache_load(), .valid_buf2_sb(valid_buf2_sb)
  );

  // --- Clock and Reset Generation (Same as previous version) ---
  initial begin clk = 0; forever #(CLK_PERIOD / 2) clk = ~clk; end
  initial begin
    rstn = 1'b0; valid = 1'b0; commit = 1'b0; flush = 1'b0;
    for (int i = 0; i < 4096; i++) begin
      expected_memory[i] = 8'h00; // Initialize memory to zero
    end
    repeat (5) @(posedge clk);
    rstn = 1'b1; @(posedge clk);
    $display("Reset finished, starting built-in stimulus...");
    run_test();
  end

  // --- Stimulus Driving Task (Core change point) ---
  task run_test();
    //
    // {{STIMULUS_INSERTION_POINT}}
    // The Python script will replace this with all generated SystemVerilog stimulus code.
    //

    // Wait for the final instructions to complete
    repeat(50) @(posedge clk);
    $display("All built-in stimulus has been executed, test finished.");
    $finish;
  endtask

  // --- Result Checker and AXI Slave Model (Same as previous version) ---
  // (The code for the result checker and AXI slave model is omitted here as it's identical to the last version)
  logic check_passed;
  logic [31:0] expected_data;
  logic [11:0] last_load_addr_temp;
  assign last_load_addr_temp = last_load_addr[11:0]; // Extract lower 8 bits for memory access
  always @(*) begin
    case(last_load_type)
        `LD_W: expected_data = {expected_memory[last_load_addr_temp+3], expected_memory[last_load_addr_temp+2], expected_memory[last_load_addr_temp+1], expected_memory[last_load_addr_temp]};
        `LD_H: expected_data = {{16{expected_memory[last_load_addr_temp+1][7]}}, expected_memory[last_load_addr_temp+1][6:0], expected_memory[last_load_addr_temp]};
        `LD_B: expected_data = {{24{expected_memory[last_load_addr_temp][7]}}, expected_memory[last_load_addr_temp][6:0]};
        default: expected_data = 32'h00000000;
      endcase
  end
  always @(*) begin
    case(last_load_type)
        `LD_W: if(rdata != expected_data) check_passed = 1'b0;
              else check_passed = 1'b1; // Assume check passes by default
        `LD_H: if(rdata != expected_data) check_passed = 1'b0;
              else check_passed = 1'b1; // Assume check passes by default
        `LD_B: if(rdata != expected_data) check_passed = 1'b0;
              else check_passed = 1'b1; // Assume check passes by default
        default: check_passed = 1'b1; // Default for unknown types
      endcase
  end
  always @(posedge clk) begin
    if (!check_passed & rdata_valid) begin
      $error("Data mismatch! Type:%h Address:%h, Got:%h, Expected:%h", last_load_type, last_load_addr, rdata, expected_data);
      $finish;
    end
    else if (rdata_valid) begin // Only display on valid data
        $display("[%0t] Result correct: %h Address=%h, Read data=%h", $time, last_load_type, last_load_addr, rdata);
    end
  end
  // Using SystemVerilog's fork...join for parallel execution
// =================================================================
// Simulation Memory Model
// Uses two separate state machines to handle read and write requests
// =================================================================

// --- State Definitions ---
// Read FSM
localparam READ_IDLE  = 2'b00;
localparam READ_DELAY = 2'b01;
localparam READ_EXEC  = 2'b10;

// Write FSM
localparam WRITE_IDLE  = 2'b00;
localparam WRITE_DELAY = 2'b01;
localparam WRITE_EXEC  = 2'b10;

// --- State Registers ---
reg [1:0] read_state, next_read_state;
reg [1:0] write_state, next_write_state;
logic [3:0] read_delay_counter; // Counter for delay
logic [3:0] write_delay_counter; // Counter for delay

// --- Latches for request address and data ---
// Once a request is latched, we can process the correct address/data even if external inputs change
reg [$bits(axi_read_addr)-1:0] saved_read_addr;
reg [$bits(axi_write_addr)-1:0] saved_write_addr;
reg [$bits(axi_wdata)-1:0]      saved_wdata;


// =================================================================
// Thread 1: Read Request FSM
// =================================================================
always @(posedge clk) begin
    if (!rstn) begin
        read_state <= READ_IDLE;
    end else begin
        read_state <= next_read_state;
    end
    if (!rstn) read_delay_counter <= 0;
    else if (read_state == READ_DELAY) read_delay_counter <= read_delay_counter + 1;
    else read_delay_counter <= 0; // Reset counter

    if (!rstn) write_delay_counter <= 0;
    else if (write_state == WRITE_DELAY) write_delay_counter <= write_delay_counter + 1;
    else write_delay_counter <= 0; // Reset counter
end

always @(*) begin
    case (read_state)
      READ_IDLE: begin
        refill_enable = 1'b0; // Ensure refill is not enabled in IDLE state
        if (axi_read_addr != 0 && read_willing) next_read_state = READ_DELAY;
        else next_read_state = READ_IDLE; // If no request, stay in IDLE
      end
      READ_DELAY: begin
        // Wait for one cycle
        refill_enable = 1'b0;
        if (read_delay_counter[3]) next_read_state = READ_EXEC;
        else next_read_state = READ_DELAY; // If counter not full, stay in DELAY
      end
      READ_EXEC: begin
        // Execute read operation and prepare signals
        refill_enable = 1'b1; // Set refill_enable high for this cycle
        next_read_state = READ_IDLE; // Return to IDLE next cycle, refill_enable will go low automatically
      end
      default: begin
        next_read_state = READ_IDLE;
        refill_enable = 1'b0; // Do not enable refill in default state
      end
    endcase
end

// Timing logic for read operation (latching address and preparing data)
always @(posedge clk) begin
    // When a request is detected in IDLE state, latch the current address
    if (read_state == READ_IDLE && (axi_read_addr != 0 && read_willing)) begin
        saved_read_addr <= axi_read_addr;
    end

    // Data can be prepared in the cycle before EXEC (DELAY state)
    // or assigned directly in the EXEC cycle, depending on your timing requirements
    // Here we assign it in the same cycle as EXEC
    if (read_state == READ_EXEC) begin
        for(int i=0; i<16; i++) begin
            axi_rdata[i*8 +: 8] <= expected_memory[saved_read_addr + i];
        end
    end
end


// =================================================================
// Thread 2: Write Request FSM
// =================================================================
always @(posedge clk) begin
    if (!rstn) begin
        write_state <= WRITE_IDLE;
    end else begin
        write_state <= next_write_state;
    end
end

always @(*) begin
    // Default values
    next_write_state = write_state;
    replace_enable = 1'b0;

    case (write_state)
        WRITE_IDLE: begin
          replace_enable = 1'b0; // Ensure replace is not enabled in IDLE state
          if (axi_write_addr != 0 && write_willing) next_write_state = WRITE_DELAY;
          else next_write_state = WRITE_IDLE; // If no request, stay in IDLE
        end
        WRITE_DELAY: begin
            replace_enable = 1'b0; // Do not enable replace in DELAY state
            if (write_delay_counter[3]) begin
                // If counter is full, go to EXEC state
                next_write_state = WRITE_EXEC;
            end else begin
                // Otherwise, stay in DELAY state
                next_write_state = WRITE_DELAY;
            end
        end
        WRITE_EXEC: begin
            // Execute write operation and prepare signals
            replace_enable = 1'b1; // Set replace_enable high for this cycle
            next_write_state = WRITE_IDLE; // Return to IDLE next cycle, replace_enable will go low automatically
        end
        default: begin
          replace_enable = 1'b0; // Do not enable replace in default state
          next_write_state = WRITE_IDLE;
        end
    endcase
end

// Timing logic for write operation (latching address/data and executing write)
always @(posedge clk) begin
    // When a request is detected in IDLE state, latch the current address and data
    if (write_state == WRITE_IDLE && (axi_write_addr != 0 && write_willing)) begin
        saved_write_addr <= axi_write_addr;
        saved_wdata      <= axi_wdata;
    end

    // In EXEC state, write the latched data to memory
    if (write_state == WRITE_EXEC) begin
        for(int i=0; i<16; i++) begin
            expected_memory[saved_write_addr + i] <= saved_wdata[i*8 +: 8];
        end
    end
end

endmodule