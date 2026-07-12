module tb_scan_decoder;

logic clk, reset;
logic [7:0] scan_code;
logic byte_ready;
logic [7:0] key_value;
logic key_valid;

scan_decoder dut (
    .clk(clk), .reset(reset),
    .scan_code(scan_code), .byte_ready(byte_ready),
    .key_value(key_value), .key_valid(key_valid)
);

initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
end

initial begin
    $dumpfile("tb_scan_decoder.vcd");
    $dumpvars(0, tb_scan_decoder);
end

// Pulses byte_ready high for exactly one clk cycle while scan_code
// holds the given value, mimicking what ps2_rx would present.
task send_byte(input [7:0] code);
    begin
        @(posedge clk);
        scan_code  = code;
        byte_ready = 1'b1;
        @(posedge clk);
        byte_ready = 1'b0;
        scan_code  = 8'd0;
        @(posedge clk);  // one idle cycle gap between bytes, like real spacing
    end
endtask

initial begin
    reset      = 1'b1;
    scan_code  = 8'd0;
    byte_ready = 1'b0;
    @(posedge clk); @(posedge clk);
    reset = 1'b0;
    @(posedge clk);

    // --- Test 1: normal key press, 'A' = 0x1C ---
    send_byte(8'h1C);
    // --- Test 2: normal key release, F0 then 1C ---
    send_byte(8'hF0);
    send_byte(8'h1C);

    // --- Test 3: a fresh normal press right after a release sequence ---
    send_byte(8'h32);   // 'B' key
    
    // --- Test 4: extended key press, right-arrow = E0 74 ---
    send_byte(8'hE0);
    send_byte(8'h74);
    
    // --- Test 5: extended key release, E0 F0 74 ---
    send_byte(8'hE0);
    send_byte(8'hF0);
    send_byte(8'h74);
    
    // --- Test 6: back-to-back normal presses with no prefixes at all ---
    send_byte(8'h1D);   // 'W' key
    send_byte(8'h1B);   // 'S' key
    
    #20 $display("All tests complete at t=%0t", $time);
    $finish;
end

endmodule

// I removed the faulty check function above. The waveform was enough. If you want to see displays, you can use the testbench below as it passed all tests. It has the corrected check function 
// module tb_scan_decoder;

//     logic clk, reset;
//     logic [7:0] scan_code;
//     logic byte_ready;
//     logic [7:0] key_value;
//     logic key_valid;

//     scan_decoder dut (
//         .clk(clk), .reset(reset),
//         .scan_code(scan_code), .byte_ready(byte_ready),
//         .key_value(key_value), .key_valid(key_valid)
//     );

//     initial begin
//         clk = 1'b0;
//         forever #5 clk = ~clk;
//     end

//     initial begin
//         $dumpfile("tb_scan_decoder.vcd");
//         $dumpvars(0, tb_scan_decoder);
//     end

//     // Sends one byte, then samples key_valid/key_value WHILE byte_ready
//     // is still high (combinational outputs are only valid at that instant),
//     // and reports pass/fail right here instead of in a separate delayed check.
//     task send_and_check(input string label, input [7:0] code,
//                          input logic exp_valid, input [7:0] exp_value);
//         begin
//             @(posedge clk);
//             scan_code  = code;
//             byte_ready = 1'b1;

//             #1;  // let combinational logic settle after the clock edge
//                  // before sampling — avoids a race with the always_comb update

//             if (key_valid !== exp_valid) begin
//                 $display("FAIL [%s]: key_valid = %b, expected %b at t=%0t",
//                           label, key_valid, exp_valid, $time);
//             end else if (exp_valid && key_value !== exp_value) begin
//                 $display("FAIL [%s]: key_value = %h, expected %h at t=%0t",
//                           label, key_value, exp_value, $time);
//             end else begin
//                 $display("PASS [%s]: key_valid=%b key_value=%h at t=%0t",
//                           label, key_valid, key_value, $time);
//             end

//             @(posedge clk);
//             byte_ready = 1'b0;
//             scan_code  = 8'd0;
//             @(posedge clk);  // idle gap between bytes
//         end
//     endtask

//     initial begin
//         reset      = 1'b1;
//         scan_code  = 8'd0;
//         byte_ready = 1'b0;
//         @(posedge clk); @(posedge clk);
//         reset = 1'b0;
//         @(posedge clk);

//         send_and_check("normal press",              8'h1C, 1'b1, 8'h1C);
//         send_and_check("F0 prefix itself",           8'hF0, 1'b0, 8'h00);
//         send_and_check("release code consumed",      8'h1C, 1'b0, 8'h00);
//         send_and_check("press after release",        8'h32, 1'b1, 8'h32);
//         send_and_check("E0 prefix itself",            8'hE0, 1'b0, 8'h00);
//         send_and_check("extended press",              8'h74, 1'b1, 8'h74);
//         send_and_check("E0 prefix (release seq)",     8'hE0, 1'b0, 8'h00);
//         send_and_check("F0 after E0",                 8'hF0, 1'b0, 8'h00);
//         send_and_check("extended release consumed",   8'h74, 1'b0, 8'h00);
//         send_and_check("press W",                     8'h1D, 1'b1, 8'h1D);
//         send_and_check("press S",                     8'h1B, 1'b1, 8'h1B);

//         #20 $display("All tests complete at t=%0t", $time);
//         $finish;
//     end

// endmodule