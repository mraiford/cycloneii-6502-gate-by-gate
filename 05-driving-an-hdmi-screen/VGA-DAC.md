# A VGA output with a resistor DAC

The Cyclone II board has no video connector. The chapters send their picture to an HDMI breakout board (`make screen`), or, as an alternative, to a VGA monitor through a handful of resistors (`make screen_vga`). Both outputs use different pins of the FPGA, so they can stay wired together: the one that is not in the circuit is not driven (every unused pin is an input, tri-stated).

This file is the only place where the resistor network is explained. The chapters after this one (6 and later) use the same wiring.

## What the circuit sends

A VGA monitor wants **analog** colors: for each of red, green and blue, a voltage between 0 V (dark) and 0.7 V (full). The FPGA pins only know 0 V and 3.3 V, so a few resistors turn bits into voltages: a *digital to analog converter*, a DAC.

With **2 bits per color** each color has 4 levels (0, 1/3, 2/3, 1), and 3 colors give 4 × 4 × 4 = **64 colors**: those of the EGA card. It takes 6 pins for the colors and 2 for the sync pulses: **8 pins**.

| Signal | Pin | Goes to |
|---|---|---|
| `vga_r[1]` (most significant) | 126 | red DAC, 430 Ω |
| `vga_r[0]` | 125 | red DAC, 910 Ω |
| `vga_g[1]` | 136 | green DAC, 430 Ω |
| `vga_g[0]` | 135 | green DAC, 910 Ω |
| `vga_b[1]` | 132 | blue DAC, 430 Ω |
| `vga_b[0]` | 129 | blue DAC, 910 Ω |
| `vga_hs` | 133 | connector pin 13, through 100 Ω |
| `vga_vs` | 134 | connector pin 14, through 100 Ω |
| GND | any GND of the board | connector pins 5, 6, 7, 8, 10 |

The pins are in `../quartus/pins/vga.tcl`; change that file to use other pins.

## The resistors

For each of the three colors, two resistors join at one point, and that point goes to the connector pin of the color. The monitor itself has a 75 Ω resistor to ground for each color: that is the third resistor of the circuit.

```
 FPGA                                              VGA connector (DB-15, seen from the cable side:
 vga_r[1] ──[ 430 Ω ]──┐                            the holes of the female socket of the monitor)
                       ├────────────── pin 1  (red)
 vga_r[0] ──[ 910 Ω ]──┘                  │
                                          └── 75 Ω inside the monitor ── GND
 (the same for green, pin 2, with vga_g)
 (the same for blue,  pin 3, with vga_b)

 vga_hs ──[ 100 Ω ]── pin 13  (horizontal sync)
 vga_vs ──[ 100 Ω ]── pin 14  (vertical sync)

 GND ── pins 5, 6, 7, 8 and 10
```

The most significant bit has half the resistance, so it counts twice as much as the other one. Together, with 3.3 V on the pins and 75 Ω in the monitor, the voltages are:

| `[1:0]` | Level | Voltage |
|---|---|---|
| `00` | 0 | 0 V |
| `01` | 1/3 | 0.25 V |
| `10` | 2/3 | 0.49 V |
| `11` | 1 | 0.67 V |

That is close enough to the 0.7 V that the monitor expects. If you have 390 Ω and 820 Ω resistors instead, they work too (0.73 V at full level). Use 1 % or 5 % resistors, all three colors alike: what matters most is that the two resistors of a color keep the ratio 1 : 2.

The DB-15 connector pins, if you cut a VGA cable instead: 1 red, 2 green, 3 blue, 5 to 8 and 10 ground, 13 horizontal sync, 14 vertical sync. Pins 4, 9, 11, 12 and 15 are not needed (monitor identification, the DDC data, is not used here).

**Careful**: the pins of the FPGA give 3.3 V. Never connect a 5 V signal to them, and connect the grounds of the board and of the monitor together (the connector does it). Check the wiring with the board unplugged from the monitor if you are not sure.

## The colors

The picture of the chapters has 8 bits for each color. The module `vga.v` keeps the 2 most significant ones, rounded to the nearest of the four levels 0, 85, 170 and 255 (hexadecimal 00, 55, AA and FF).

### The 64 colors of the EGA

With the two bits of red, green and blue, as a number `RRGGBB` of the table, the color is the one of the EGA card: each pair of bits is the level 00 / 55 / AA / FF.

### The 16 colors of the IBM PC

They are 16 of those 64 colors. Chapter 6 has them in `palette-ibm16.hex`. Use them with `make palette NAME=ibm16`.

| Number | Color | R G B | Number | Color | R G B |
|---|---|---|---|---|---|
| 0 | black | 0 0 0 | 8 | dark gray | 1 1 1 |
| 1 | blue | 0 0 2 | 9 | light blue | 1 1 3 |
| 2 | green | 0 2 0 | 10 | light green | 1 3 1 |
| 3 | cyan | 0 2 2 | 11 | light cyan | 1 3 3 |
| 4 | red | 2 0 0 | 12 | light red | 3 1 1 |
| 5 | magenta | 2 0 2 | 13 | light magenta | 3 1 3 |
| 6 | brown | 2 1 0 | 14 | yellow | 3 3 1 |
| 7 | light gray | 2 2 2 | 15 | white | 3 3 3 |

(R G B are the levels 0 to 3 of each color.)

### The 16 colors of the Commodore 64, approximated

The original book's palette is the Commodore 64 with 8 bits for each color. Four levels per color cannot reproduce it exactly, but each of the sixteen colors can be moved to the nearest of the 64. Chapter 6 has them in `palette-c64vga.hex`; use them with `make palette NAME=c64vga`. (The normal `palette-c64.hex` works too: `vga.v` rounds each color by itself, but several of its colors end up as muddy grays.)

| Number | Color | R G B | Number | Color | R G B |
|---|---|---|---|---|---|
| 0 | black | 0 0 0 | 8 | orange | 2 1 0 |
| 1 | white | 3 3 3 | 9 | brown | 1 0 0 |
| 2 | red | 2 0 0 | 10 | light red | 3 1 1 |
| 3 | cyan | 1 2 2 | 11 | dark gray | 1 1 1 |
| 4 | purple | 2 1 2 | 12 | gray | 1 1 1 |
| 5 | green | 1 2 1 | 13 | light green | 2 3 2 |
| 6 | blue | 0 0 2 | 14 | light blue | 1 1 3 |
| 7 | yellow | 3 3 1 | 15 | light gray | 2 2 2 |

Dark gray and gray become the same color: the DAC has only four levels.

## Building and trying it

```
make screen_vga          # build/screen_vga/screen_vga.sof
make flash-screen_vga    # sends it to the board
```

The monitor should show the 640 × 480 test pattern of chapter 4, at about 59.5 Hz: the pixel clock is 25 MHz, and VGA asks for 25.175 MHz, which every monitor accepts. Nothing is checked on a real monitor yet.

## Option: 9 bits, 512 colors

Three bits per color give 8 levels, and 8 × 8 × 8 = 512 colors. It takes 9 pins for the colors (11 with the sync pulses), and three resistors per color, in the ratio 1 : 2 : 4:

| Bit | Resistor |
|---|---|
| most significant | 470 Ω |
| middle | 1 kΩ |
| least significant | 2 kΩ |

(full level: 0.71 V.) The three extra pins are in `../quartus/pins/vga9.tcl`:

| Signal | Pin | Goes to |
|---|---|---|
| `vga_r[2]` (most significant) | 139 | red DAC, 470 Ω |
| `vga_g[2]` | 137 | green DAC, 470 Ω |
| `vga_b[2]` | 141 | blue DAC, 470 Ω |

The bits `[1]` and `[0]` keep their pins, but with 1 kΩ and 2 kΩ instead of 430 Ω and 910 Ω. Build it with:

```
make screen_vga9          # build/screen_vga9/screen_vga9.sof
make flash-screen_vga9    # sends it to the board
```

`screen_vga9` defines the macro `VGA9` (and `VGA`): `vga.v` then keeps the 3 most significant bits of each color (`value[7:5]`), and `screen.v` widens the three color ports to 3 bits. The palettes of the chapter 6 then have more than 16 reachable colors, but its pictures still use only 16.
