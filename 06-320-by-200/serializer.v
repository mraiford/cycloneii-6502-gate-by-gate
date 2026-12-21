// Chapter 6 uses the serializer from chapter 5. This file is a copy of it, unchanged.
// Chapter 5: the serializer. It takes the ten bits of a code, all at once,
// and sends them out one after the other on a single wire, bit 0 first.
module serializer (
    input  wire       pixel_clk,    // one tick, one code of ten bits
    input  wire       fast_clk,     // five ticks for each code
    input  wire       reset,        // 1: wait
    input  wire [9:0] code,
    output wire       serial,       // the ten bits, one after the other
    output wire       serial_n      // the opposite of serial (only the Cyclone II fills it in)
);
`ifdef ALTERA
    // Cyclone II: no ten-bit serializer, so we build one. The pixel clock is 25 MHz
    // and the fast clock 125 MHz: five fast ticks for each code. Each tick sends
    // two bits, one on the rising edge and one on the falling edge, using the
    // DDR output cell next to the pin (altddio_out).
    //
    // On the pixel clock: keep the code, and flip a marker once per pixel.
    reg [9:0] held   = 0;
    reg       marker = 0;
    always @(posedge pixel_clk) begin
        held   <= code;
        marker <= ~marker;
    end

    // On the fast clock: when the marker has just changed, a new code is there,
    // so take it. Otherwise move on by two bits.
    reg       marker_seen = 0;
    reg [9:0] shift       = 0;
    always @(posedge fast_clk) begin
        marker_seen <= marker;
        if (reset)
            shift <= 0;
        else if (marker != marker_seen)
            shift <= held;
        else
            shift <= {2'b00, shift[9:2]};
    end

    altddio_out #(
        .intended_device_family ("Cyclone II"),
        .width                 (1),
        .lpm_type              ("altddio_out")
    ) out (
        .outclock (fast_clk),
        .datain_h (shift[0]),       // first bit, on the rising edge
        .datain_l (shift[1]),       // second bit, on the falling edge
        .dataout  (serial)
    );

    altddio_out #(
        .intended_device_family ("Cyclone II"),
        .width                 (1),
        .invert_output         ("ON"),
        .lpm_type              ("altddio_out")
    ) out_n (
        .outclock (fast_clk),
        .datain_h (shift[0]),
        .datain_l (shift[1]),
        .dataout  (serial_n)
    );
`else
    assign serial_n = ~serial;
    // OSER10 is a part of the chip, like the PLL: a ten-bit serializer that
    // sits right next to a pin. It sends one bit on each edge of the fast
    // clock, the rising one and the falling one: ten bits in five ticks.
    OSER10 ten_to_one (
        .PCLK  (pixel_clk),
        .FCLK  (fast_clk),
        .RESET (reset),
        .D0    (code[0]),
        .D1    (code[1]),
        .D2    (code[2]),
        .D3    (code[3]),
        .D4    (code[4]),
        .D5    (code[5]),
        .D6    (code[6]),
        .D7    (code[7]),
        .D8    (code[8]),
        .D9    (code[9]),
        .Q     (serial)
    );
`endif
endmodule
