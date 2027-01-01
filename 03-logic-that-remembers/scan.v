// Chapter 3, on the board: one light runs back and forth along the eight LEDs,
// ten steps a second.
`include "../clock.vh"
module top (
    input  wire       clk,      // the board's 27 MHz clock
    output wire [7:0] led
);
    wire       step;
    wire [7:0] light;

    // A tenth of a second is CLOCK_HZ / 10 ticks of the clock.
    timer #(.PERIOD(`CLOCK_HZ / 10)) step_timer (
        .clk   (clk),
        .pulse (step)
    );

    scanner light_scanner (
        .clk   (clk),
        .step  (step),
        .light (light)
    );

    // On this board an LED lights up when its pin is LOW, so we invert them.
    assign led = ~light;
endmodule
