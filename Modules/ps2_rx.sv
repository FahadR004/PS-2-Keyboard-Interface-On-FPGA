module ps2_rx (
    input logic clk, reset,
    input logic ps2_clk_sync,
    input logic ps2_data_sync,

    output logic [7:0] scan_code,
    output logic byte_ready,
    output logic parity_error
);


logic [11:0] shift_reg;
logic ps2_clk_prev, falling_edge;
logic [3:0] bit_counter; // switched to logic because int is 32-bits long

// Would introduce multiple clock domain issues
// always_ff @(negedge ps2_clk_sync) 
always_ff @(posedge clk) begin
    if (reset)
        ps2_clk_prev <= 1'b1;
    else
        ps2_clk_prev <= ps2_clk_sync;
end
// Prev, Sync 
// 0 0 
// 0 1 
// 1 0 --- Only time it's going to be high, so simple equation A & ~B
// 1 1 
assign falling_edge = ps2_clk_prev & ~ps2_clk_sync;

always_ff @(posedge clk) begin
    if (reset) begin
        bit_counter <= '0;
        shift_reg <= 11'd0;
    end else begin
        if (bit_counter == 11'd11) begin // Placed in own branch. Otherwise, if it was dependent on falling edge condition, you would lose the start bit, resetting the counter and all your bytes would be off-by-one.
                bit_counter <= '0;
        end else if (falling_edge && bit_counter == 0 && ps2_data_sync == 0) begin
            bit_counter <= bit_counter + 1;
            shift_reg[0] <=  ps2_data_sync; // Non-blocking assign hai ooper
        end else if (falling_edge && bit_counter != 0) begin
                bit_counter <= bit_counter + 1;
                shift_reg[bit_counter] <= ps2_data_sync;                
            end
    end
        
end

// Output Logic
always_ff @(posedge clk) begin
    if (reset) begin
        byte_ready <= 1'b0;
        parity_error <= 1'b0;
        scan_code <= 8'd0;        
    end
    else begin
        if (bit_counter == 4'd11) begin
            scan_code <= shift_reg[8:1];
            parity_error <= ~(^shift_reg[9:1]);
            byte_ready <= (shift_reg[10] == 1'b1) &&
                          (^shift_reg[9:1] == 1'b1);
        end else begin
            byte_ready <= 1'b0;
        end
    end

end
    
endmodule

