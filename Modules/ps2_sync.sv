module ps2_sync (
    input logic clk, 
    input logic ps2_clk_raw,
    input logic ps2_data_raw,

    output logic ps2_clk_sync,
    output logic ps2_data_sync
);

logic ps2_clk_r1, ps2_data_r1;
logic ps2_clk_r2, ps2_data_r2;


always_ff @ (posedge clk)
    begin
        ps2_clk_r1 <= ps2_clk_raw;
        ps2_data_r1 <= ps2_data_raw;
        ps2_clk_r2 <= ps2_clk_r1;
        ps2_data_r2 <= ps2_data_r1;
    end

assign ps2_clk_sync = ps2_clk_r2;
assign ps2_data_sync = ps2_data_r2;
    
endmodule
