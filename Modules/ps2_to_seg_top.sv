module ps2_to_seg_top (
    input  logic clk,
    input  logic KEY0,

    input  logic ps2_clk_raw,
    input  logic ps2_data_raw,

    output logic [6:0] HEX1,   // upper nibble 
    output logic [6:0] HEX0    // lower nibble
);

    logic reset;
    assign reset = ~KEY0;
    logic ps2_clk_sync, ps2_data_sync;
    logic [7:0] scan_code;
    logic byte_ready, parity_error;
    logic [7:0] key_value;
    logic key_valid;

    ps2_sync u_sync (
        .clk(clk),
        .ps2_clk_raw(ps2_clk_raw),
        .ps2_data_raw(ps2_data_raw),
        .ps2_clk_sync(ps2_clk_sync),
        .ps2_data_sync(ps2_data_sync)
    );

    ps2_rx u_rx (
        .clk(clk),
        .reset(reset),
        .ps2_clk_sync(ps2_clk_sync),
        .ps2_data_sync(ps2_data_sync),
        .scan_code(scan_code),
        .byte_ready(byte_ready),
        .parity_error(parity_error)
    );

    scan_decoder u_decoder (
        .clk(clk),
        .reset(reset),
        .scan_code(scan_code),
        .byte_ready(byte_ready),
        .key_value(key_value),
        .key_valid(key_valid)
    );

    // key_value needs to be HELD, not just pulsed. Because it only appear for one clock cycle when key_valid is high 
    logic [7:0] key_value_reg;

    always_ff @(posedge clk) begin
        if (reset)
            key_value_reg <= 8'd0;
        else if (key_valid)
            key_value_reg <= key_value;
    end

    seg7_display u_display (
        .key_value(key_value_reg),
        .seg_hi(HEX1),
        .seg_lo(HEX0)
    );

endmodule