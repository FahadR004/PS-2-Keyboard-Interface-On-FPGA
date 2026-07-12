module tb_ps2_rx;

logic clk, reset;
logic ps2_clk_raw, ps2_data_raw;
logic ps2_clk_sync, ps2_data_sync;
logic [7:0] scan_code;
logic byte_ready, parity_error;

ps2_sync u_sync (
    .clk(clk),
    .ps2_clk_raw(ps2_clk_raw), .ps2_data_raw(ps2_data_raw),
    .ps2_clk_sync(ps2_clk_sync), .ps2_data_sync(ps2_data_sync)
);

ps2_rx u_rx (
    .clk(clk), .reset(reset),
    .ps2_clk_sync(ps2_clk_sync), .ps2_data_sync(ps2_data_sync),
    .scan_code(scan_code), .byte_ready(byte_ready), .parity_error(parity_error)
);

initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;   // 10ns period system clock
end

initial begin
    $dumpfile("tb_ps2_rx.vcd");
    $dumpvars(0, tb_ps2_rx);
end

// Bit timing loosely modeled on real PS2 (~60us/bit); scaled down here for faster sim
localparam HALF_BIT = 3000; // ns

task send_bit(input logic bit_val);
    begin
        ps2_data_raw = bit_val;
        #500;                    // small setup time before clock falls
        ps2_clk_raw = 1'b0;
        #HALF_BIT;
        ps2_clk_raw = 1'b1;
        #HALF_BIT;
    end
endtask

task send_byte(input [7:0] data);
    logic parity;
    integer i;
    begin
        parity = ~(^data);  // odd parity bit
        send_bit(1'b0);              // start bit
        for (i = 0; i < 8; i = i + 1)
            send_bit(data[i]);       // LSB first
        send_bit(parity);            // parity bit
        send_bit(1'b1);              // stop bit
    end
endtask

initial begin
    reset = 1'b1;
    ps2_clk_raw  = 1'b1;
    ps2_data_raw = 1'b1;
    #50 reset = 1'b0;

    #2000;
    send_byte(8'h1C);
    #5000;
    if (scan_code == 8'h1C && !parity_error)
        $display("PASS byte 1: scan_code = %h", scan_code);
    else
        $display("FAIL byte 1: scan_code = %h parity_error=%b", scan_code, parity_error);

    send_byte(8'h32);   // a different scan code for the second byte
    #5000;
    if (scan_code == 8'h32 && !parity_error)
        $display("PASS byte 2: scan_code = %h", scan_code);
    else
        $display("FAIL byte 2: scan_code = %h parity_error=%b", scan_code, parity_error);
        
    #2000 $finish;
end

always @(posedge byte_ready)
    $display("byte_ready pulsed: scan_code=%h parity_error=%b at t=%0t", scan_code, parity_error, $time);

endmodule
