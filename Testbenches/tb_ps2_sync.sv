module tb_ps2;

logic clk; 
logic ps2_clk_raw;
logic ps2_data_raw;

logic ps2_clk_sync;
logic ps2_data_sync;

ps2_sync dut (
    .clk (clk),
    .ps2_clk_raw  (ps2_clk_raw),
    .ps2_data_raw (ps2_data_raw),
    .ps2_clk_sync (ps2_clk_sync),
    .ps2_data_sync(ps2_data_sync)
);
 
initial 
    begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

initial 
    begin
        $dumpfile("tb_ps2");
        $dumpvars(0, tb_ps2);    
    end


initial 
    begin
        ps2_clk_raw  = 1'b1;
        ps2_data_raw = 1'b1;

        // Wait a bit, then toggle inputs at a time NOT aligned to clk edges
        #13 ps2_data_raw = 1'b0;   // change data first
        #7  ps2_clk_raw  = 1'b0;   // then clock falls (simulating one bit's worth)

        #22 ps2_clk_raw  = 1'b1;   // clock rises again
        #17 ps2_data_raw = 1'b1;

        $finish;
    end

always @(posedge clk)
    begin
        $display("t=%0t | raw(clk=%b data=%b) sync(clk=%b data=%b)",
                  $time, ps2_clk_raw, ps2_data_raw, ps2_clk_sync, ps2_data_sync);
    end

endmodule
