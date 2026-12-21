module bcd_counter4(
    input logic clk,
    input logic rst,
    output logic [3:1] ena,
    output logic [15:0] q
);
assign ena[1] = (q[3:0] == 4'd9 ? 1: 0);
assign ena[2] = ena[1] & (q[7:4] == 4'd9 ? 1: 0);
assign ena[3] = ena[2] & (q[11:8] == 4'd9 ? 1: 0);
//assign ena[4] = ena[3] & (q[15:12] == 4'd9 ? 1: 0);
always_ff @(posedge clk)begin
    if(rst)begin
        q <= '0;
    end
    else begin
        if(q[3:0] == 4'd9)begin
            q[3:0] <= '0;
        end
        else begin
            q[3:0] <= q[3:0] + 1;
        end
        if(ena[1])begin
            if(q[7:4] == 4'd9)begin
                q[7:4] <= '0;
            end
            else begin
                q[7:4] <= q[7:4] + 1;
            end
        end
        if(ena[2])begin
            if(q[11:8] == 4'd9)begin
                q[11:8] <= '0;
            end
            else begin
                q[11:8] <= q[11:8] + 1;
            end
        end
        if(ena[3])begin
            if(q[15:12] == 4'd9) begin
                q[15:12] <= '0;
            end
            else begin
                q[15:12] <= q[15:12] +1;
            end

        end
    end
end


endmodule
