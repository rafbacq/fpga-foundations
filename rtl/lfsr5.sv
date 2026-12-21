module lfsr5(
    input logic clk,
    input logic rst,
    output logic [4:0] q
);


always_ff  @(posedge clk)begin
    if(rst)begin
        q <= 5'b00001;
    end
    else begin
        if(q[0])begin
            q <= (q >> 1) ^ 5'b10100; //5'b10100 flips 4th and 2nd position simultaneously.
        end
        else begin
            q <= q >> 1;
        end
    end
end


endmodule
