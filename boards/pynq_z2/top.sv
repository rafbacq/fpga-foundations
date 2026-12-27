//PYNQ-Z2 has four push buttons and four individual LEDs
//125 MHz Clock
/*
|  |  |
|---|---|
| LED 0    | Continuously blink approximately once per second |
| LED 1    | Counter bit 0 |
| LED 2    | Counter bit 1 |
| LED 3    | Counter bit 2 |
| Button 0 | Reset the button counter |
| Button 1 | Increment the button counter |
| Button 2 | Unused |
| Button 3 | Unused |
*/
module top(
    input logic sysclk,
    input logic [3:0] btn,
    output logic [3:0] led
);
//use submodule instantiation here
logic [26:0] blink_count;
logic increment_pulse;
logic reset_level;
counter #(.WIDTH(27)) my_counter(
    .clk(sysclk),
    .rst(1'b0), //keep reset low
    .en(1'b1), //keep reading in permanently high
    .count(blink_count)
);
assign led[0] = blink_count[26];

debounce increment_debouncer(
    .clk(sysclk),
    .rst(1'b0),
    .btn_in(btn[1]),
    .btn_level(),
    .btn_press(increment_pulse)
);
debounce reset_debouncer(
    .clk(sysclk),
    .rst(1'b0),
    .btn_in(btn[0]),
    .btn_level(reset_level),
    .btn_press()
);
counter #(.WIDTH(3)) my_counter2(
    .clk(sysclk),
    .rst(reset_level),
    .en(increment_pulse),
    .count(led[3:1])
);

endmodule
