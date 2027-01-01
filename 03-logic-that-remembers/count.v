// Chapter 3, on the board: a counter runs on the eight LEDs, four steps a second.
// Hold button S1 to send it back to zero. Hold button S2 to make it wait.
`include "../clock.vh"
module top (
    input  wire       clk,      // the board's 27 MHz clock
    input  wire       btn1,
    input  wire       btn2,
    output wire [7:0] led
);
    wire       step;
    wire [7:0] count;

    // A quarter of a second is CLOCK_HZ / 4 ticks of the clock.
    timer #(.PERIOD(`CLOCK_HZ / 4)) step_timer (
        .clk   (clk),
        .pulse (step)
    );

    // The counter moves when the timer says so, unless S2 is held down.
`ifdef ALTERA
    // Cyclone II board: a button is low while it is pressed.
    wire reset_btn = ~btn1;
    wire hold_btn  = ~btn2;
`else
    wire reset_btn = btn1;
    wire hold_btn  = btn2;
`endif

    counter step_counter (
        .clk    (clk),
        .reset  (reset_btn),
        .enable (step & ~hold_btn),
        .count  (count)
    );

    // The eight LEDs show the count in binary, led[0] being worth one.
    // On this board an LED lights up when its pin is LOW, so we invert them.
    assign led = ~count;
endmodule
