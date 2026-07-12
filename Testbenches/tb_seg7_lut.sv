// For reference:
//  aaaa
// f    b
// f    b
//  gggg
// e    c
// e    c
//  dddd


module tb_seg7_lut;

    logic [3:0] hex_value;
    logic [6:0] seg;

    seg7_lut dut (
        .hex_value(hex_value),
        .seg(seg)
    );

    // Expected patterns, indexed the same way as the DUT's case statement
    logic [6:0] expected [0:15]; // 15 elements each with 7-bit values

    initial begin
        expected[0]  = 7'b1000000;
        expected[1]  = 7'b1111001;
        expected[2]  = 7'b0100100;
        expected[3]  = 7'b0110000;
        expected[4]  = 7'b0011001;
        expected[5]  = 7'b0010010;
        expected[6]  = 7'b0000010;
        expected[7]  = 7'b1111000;
        expected[8]  = 7'b0000000;
        expected[9]  = 7'b0010000;
        expected[10] = 7'b0001000;
        expected[11] = 7'b0000011;
        expected[12] = 7'b1000110;
        expected[13] = 7'b0100001;
        expected[14] = 7'b0000110;
        expected[15] = 7'b0001110;
    end

    integer i;
    initial begin
        $dumpfile("tb_seg7_lut.vcd");
        $dumpvars(0, tb_seg7_lut);

        #10; // let initial block above populate the expected array first

        for (i = 0; i < 16; i = i + 1) begin
            hex_value = i[3:0];
            #10; // allow combinational logic to settle

            if (seg !== expected[i])
                $display("FAIL: hex_value=%h seg=%b expected=%b at t=%0t",
                          hex_value, seg, expected[i], $time);
            else
                $display("PASS: hex_value=%h seg=%b at t=%0t",
                          hex_value, seg, $time);
        end

        $display("Exhaustive test complete.");
        $finish;
    end

endmodule