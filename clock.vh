/* Tell the Verilog sources which board they are built for, and give them the
   clock of that board. The Tang Nano 20K build does not define ALTERA. */
`ifndef CLOCK_VH
`define CLOCK_VH

`ifdef ALTERA
    // Cyclone II EP2C5T144 board: a 50 MHz crystal.
    `define CLOCK_HZ 50_000_000
    // The pixel clock is 25 MHz: the crystal divided by two.
    `define PIXEL_HZ 25_000_000
`else
    // Tang Nano 20K: a 27 MHz crystal, and a 25.2 MHz pixel clock from the PLL.
    `define CLOCK_HZ 27_000_000
    `define PIXEL_HZ 25_200_000
`endif

`endif
