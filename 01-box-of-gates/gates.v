// Chapter 1, second circuit: six gates at once, one per LED.
module top (
    input  wire       btn1,
    input  wire       btn2,
    output wire [5:0] led
);
    // Six gates, all looking at the same two buttons, all the time.
    wire [5:0] gate;

`ifdef ALTERA
    // Cyclone II board: the buttons are low when pressed.
    // Due to the internal pull-up resistor, the buttons are low when pressed.
    wire a = ~btn1;
    wire b = ~btn2;
`else
    wire a = btn1;
    wire b = btn2;
`endif

    assign gate[0] =   a & b;     // AND
    assign gate[1] =   a | b;     // OR
    assign gate[2] =   a ^ b;     // XOR
    assign gate[3] = ~(a & b);    // NAND
    assign gate[4] = ~(a | b);    // NOR
    assign gate[5] = ~(a ^ b);    // XNOR

    // On this board an LED lights up when its pin is LOW,
    // so we invert all six before sending them out.
    assign led = ~gate;
endmodule
