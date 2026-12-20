// Chapter 1, first circuit: one gate between two buttons and an LED.
module top (
    input  wire btn1,
    input  wire btn2,
    output wire led
);
    // On this board an LED lights up when its pin is LOW,
    // so we invert the result of the gate before sending it out.
`ifdef ALTERA
    // Cyclone II board: the buttons are low when pressed. This is due to the cyclone ii only 
    //having an internal pull-up resistor.
    assign led = ~(~btn1 & ~btn2);
`else
    assign led = ~(btn1 & btn2);
`endif
endmodule
