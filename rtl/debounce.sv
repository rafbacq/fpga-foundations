module debounce #(parameter int STABLE_CYCLES = 1250000)( //run at 125 Mhz
    input logic clk,
    input logic rst,
    input logic btn_in,
    output logic btn_level,
    output logic btn_press
);
logic btn_meta; //metastability: struggling to settle on a value
logic btn_sync; //waits before settling output.
//having the second flip flop reduces the probability of metastability propagating into rest of circuit
logic [$clog2(STABLE_CYCLES)-1:0] stable_count; //accept button press afater it has remained
//stable for this amount of cycles

always_ff @(posedge clk) begin
    if(rst) begin
        btn_meta <= '0;
        btn_sync <= '0;
    end
    else begin
        btn_meta <= btn_in;
        btn_sync <= btn_meta;

    end
end
//check if someone actually pressed the button
always_ff @(posedge clk) begin
    btn_press <= '0;
    if(rst)begin
        stable_count <= '0;
        btn_level <= '0;
        btn_press <= '0;
    end
    else begin
        if(btn_sync == btn_level) begin
            stable_count <= '0;
        end
        else begin
            if(int'(stable_count) == STABLE_CYCLES -1) begin // int'() changes the counter to 32-bit
            // integer for comparison

                btn_level <= btn_sync;
                stable_count <= '0;
                if(btn_sync) begin
                    btn_press <=1;
                end

            end
            else begin
                stable_count <= stable_count + 1;
            end
        end

    end


end




endmodule
