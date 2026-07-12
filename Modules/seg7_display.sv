module seg7_display (
    input  logic [7:0] key_value,
    output logic [6:0] seg_hi,   // drives HEX1 (upper nibble)
    output logic [6:0] seg_lo    // drives HEX0 (lower nibble)
);
    // Instantiates two to display both hex values of a character (1C for A)
    seg7_lut u_hi (.hex_value(key_value[7:4]), .seg(seg_hi));
    seg7_lut u_lo (.hex_value(key_value[3:0]), .seg(seg_lo));

endmodule
