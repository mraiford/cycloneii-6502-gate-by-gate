// Chapter 5, the VGA option: the same picture on an analog VGA monitor.
// Eight bits for each color are far too many for a resistor ladder, so each
// color is cut down to two bits: four levels, 0, 1/3, 2/3 and full. Two bits of
// each of red, green and blue make 64 colors, the ones of the EGA card. The
// sixteen colors of the IBM PC are among them. See VGA-DAC.md for the resistors.
`ifdef VGA9
`define VGA_BITS 3
`else
`define VGA_BITS 2
`endif
module vga (
    input  wire       clk,         // the pixel clock
    input  wire [7:0] red,
    input  wire [7:0] green,
    input  wire [7:0] blue,
    input  wire       hsync,       // LOW during the pulse: this is what VGA wants too
    input  wire       vsync,
    input  wire       visible,
    output reg  [`VGA_BITS-1:0] vga_r,
    output reg  [`VGA_BITS-1:0] vga_g,
    output reg  [`VGA_BITS-1:0] vga_b,
    output reg        vga_hs,
    output reg        vga_vs
);
`ifdef VGA9
    // VGA9 option: three bits, eight levels: the three most significant bits of the color.
    function [2:0] level(input [7:0] value);
        level = value[7:5];
    endfunction
`else
    // The nearest of the four levels: 0, 85, 170, 255.
    function [1:0] level(input [7:0] value);
        if      (value < 43)  level = 2'd0;
        else if (value < 128) level = 2'd1;
        else if (value < 213) level = 2'd2;
        else                  level = 2'd3;
    endfunction
`endif

    // Registers, so that the colors and the sync pulses change together.
    // Outside the picture the monitor wants black.
    always @(posedge clk) begin
        vga_r  <= visible ? level(red)   : 0;
        vga_g  <= visible ? level(green) : 0;
        vga_b  <= visible ? level(blue)  : 0;
        vga_hs <= hsync;
        vga_vs <= vsync;
    end
endmodule
