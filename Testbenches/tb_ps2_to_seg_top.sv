module tb_ps2_to_seg_top;

    logic clk, reset;
    logic ps2_clk_raw, ps2_data_raw;
    logic [6:0] HEX1, HEX0;

    ps2_to_seg_top dut (
        .clk(clk), .reset(reset),
        .ps2_clk_raw(ps2_clk_raw), .ps2_data_raw(ps2_data_raw),
        .HEX1(HEX1), .HEX0(HEX0)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("tb_ps2_to_seg_top.vcd");
        $dumpvars(0, tb_ps2_to_seg_top);
    end

    localparam HALF_BIT = 3000;

    task send_bit(input logic bit_val);
        begin
            ps2_data_raw = bit_val;
            #500;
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
            parity = ~(^data);
            send_bit(1'b0);
            for (i = 0; i < 8; i = i + 1)
                send_bit(data[i]);
            send_bit(parity);
            send_bit(1'b1);
        end
    endtask

    // Expected active-low segment patterns for the two hex digits we test
    // (reusing the same table as seg7_lut's testbench)
    function [6:0] expected_seg(input [3:0] val);
        case (val)
            4'h0: expected_seg = 7'b1000000;
            4'h1: expected_seg = 7'b1111001;
            4'hC: expected_seg = 7'b1000110;
            4'h3: expected_seg = 7'b0110000;
            4'h2: expected_seg = 7'b0100100;
            default: expected_seg = 7'b1111111;
        endcase
    endfunction

    initial begin
        reset = 1'b1;
        ps2_clk_raw  = 1'b1;
        ps2_data_raw = 1'b1;
        #50 reset = 1'b0;

        #2000;
        send_byte(8'h1C);   // 'A' key -> expect HEX1=1, HEX0=C
        #2000;

        if (HEX1 === expected_seg(4'h1) && HEX0 === expected_seg(4'hC))
            $display("PASS: 'A' key (1C) -> HEX1=%b HEX0=%b at t=%0t", HEX1, HEX0, $time);
        else
            $display("FAIL: 'A' key (1C) -> HEX1=%b HEX0=%b (expected %b / %b) at t=%0t",
                      HEX1, HEX0, expected_seg(4'h1), expected_seg(4'hC), $time);

        // Second key: 'B' = 0x32 -> expect HEX1=3, HEX0=2
        send_byte(8'h32);
        #2000;

        if (HEX1 === expected_seg(4'h3) && HEX0 === expected_seg(4'h2))
            $display("PASS: 'B' key (32) -> HEX1=%b HEX0=%b at t=%0t", HEX1, HEX0, $time);
        else
            $display("FAIL: 'B' key (32) -> HEX1=%b HEX0=%b (expected %b / %b) at t=%0t",
                      HEX1, HEX0, expected_seg(4'h3), expected_seg(4'h2), $time);

        // Release sequence: confirm display does NOT change on F0 <code>
        send_byte(8'hF0);
        send_byte(8'h32);
        #2000;

        if (HEX1 === expected_seg(4'h3) && HEX0 === expected_seg(4'h2))
            $display("PASS: display held steady through release at t=%0t", $time);
        else
            $display("FAIL: display changed on release, HEX1=%b HEX0=%b at t=%0t", HEX1, HEX0, $time);

        #2000 $finish;
    end

endmodule