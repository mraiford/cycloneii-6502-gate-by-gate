// Memory and buttons, for the test benches. make test-hw-NAME defines ALTERA,
// and the RAM then has the size it has in the chip (see ram.v).
// The buttons of the board are low while pressed:
// the test benches think "1 is pressed" and connect them with BTN(...).
`ifdef ALTERA
`define RAM_BYTES 4096
`define BTN(b) (~(b))
// The ROM keeps the first and the last 2 KB: address a gives the byte of the full file at ROM_SLOT(a).
`define ROM_SLOT(a) {{3{a[13]}}, a[10:0]}
`else
`define RAM_BYTES 32768
`define BTN(b) (b)
`define ROM_SLOT(a) (a)
`endif
