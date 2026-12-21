module priority_encoder8(
    input logic [7:0] in,
    output logic [2:0] pos
);
always_comb begin
    pos = '0;

    for(int k = 7; k >= 0; k--)begin
        // Check the current bit
        if(in[k])begin
            pos =k[2:0]; //only need last 3 bits
        end
        // Update pos if appropriate
    end
end
endmodule
