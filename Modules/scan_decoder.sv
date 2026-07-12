// Press = the moment your finger pushes the key down and the switch closes. The keyboard's internal controller detects this and sends the scan code once.
// Release = the moment you lift your finger and the switch opens. The keyboard sends F0 + the same scan code once.
// For specific special keys, like arrow keys, ctrl etc, we prepend E0 with the scan code and after release too
// 1C -> F0 -> 1C   // 1C = A
// E0 -> 74 -> E0 -> F0 -> 74  // 74 = Right Key


module scan_decoder (
    input logic clk, reset, 
    input logic [7:0] scan_code,
    input logic byte_ready,
    output logic [7:0] key_value,
    output logic key_valid
);

typedef enum logic [1:0] {
        NORMAL,
        EXPECT_BREAK,
        EXPECT_EXTND,
        EXPECT_EXTND_BREAK
} state_t;

state_t state, next_state;

// State Register
always_ff @(posedge clk) begin
    if (reset) state <= NORMAL;
    else       state <= next_state;
end

// Next State Logic + Output Logic (Combinational)
always_comb begin
    // Defaults - will prevent latches
    next_state = state;
    key_valid  = 1'b0;
    key_value  = 8'd0;
    if (byte_ready) begin
        case (state)
            NORMAL: 
                begin
                    if (scan_code == 8'hF0) begin
                        next_state = EXPECT_BREAK;
                    end else if (scan_code == 8'hE0)  begin
                        next_state = EXPECT_EXTND;
                    end else begin
                        // Otherwise, you stay in normal state
                        key_valid = 1'b1;
                        key_value = scan_code;
                    end
                end
            EXPECT_BREAK: 
                begin
                    next_state = NORMAL;
                end 
            EXPECT_EXTND: 
                begin
                    if (scan_code == 8'hF0) begin
                        next_state = EXPECT_EXTND_BREAK;
                    end else begin
                        key_valid = 1'b1;
                        key_value = scan_code;
                        next_state = NORMAL;
                    end
                end 
            EXPECT_EXTND_BREAK: 
                begin
                    next_state = NORMAL;
                end 
            default: next_state = NORMAL; 
        endcase 
    end
end

endmodule
