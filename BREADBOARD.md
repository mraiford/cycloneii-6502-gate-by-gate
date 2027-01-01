# A breadboard for the external LEDs and buttons

The chapters use 8 LEDs and 2 push buttons outside the board. This file shows how to wire them on a solderless breadboard. The pins are in `quartus/pins/leds8.tcl` and `quartus/pins/buttons.tcl`; change those files if you wire other pins. (Chapters not yet moved to 8 LEDs still use the first six, through `quartus/pins/leds6.tcl`.)

## Parts

- 1 breadboard (half size, 400 holes, is enough)
- 8 LEDs (any color; red or green are fine); chapters not yet moved to 8 LEDs use only the first 6, and leave `led[6]` and `led[7]` off
- 8 resistors of 330 Ω to 470 Ω, for the LEDs
- 2 push buttons (4-leg, 6 mm)
- optional: 2 resistors of 10 kΩ, external pull-ups for the buttons (the FPGA has internal ones)
- about 12 male-to-female jumper wires (board to breadboard) and a few short male-to-male ones

## Wiring

| Signal | FPGA pin | Part |
|---|---|---|
| `led[0]` | 48 | LED 0 |
| `led[1]` | 47 | LED 1 |
| `led[2]` | 45 | LED 2 |
| `led[3]` | 44 | LED 3 |
| `led[4]` | 43 | LED 4 |
| `led[5]` | 42 | LED 5 |
| `led[6]` | 41 | LED 6 |
| `led[7]` | 40 | LED 7 |
| `btn1` | 51 | button 1 |
| `btn2` | 52 | button 2 |
| 3.3 V | any 3V3 pin | `+` rail |
| GND | any GND pin | `-` rail |

Never use 5 V: the FPGA pins accept 3.3 V only.

### Power rails

Join the board's 3.3 V to the red `+` rail and GND to the blue `-` rail of the breadboard. On some long breadboards the rails are split in the middle: bridge the two halves with a wire.

### LEDs: active low

The LEDs light up when the FPGA pin is **low** (0). So the current flows from 3.3 V, through the resistor and the LED, into the pin:

```
 3.3 V (+ rail) ──[ 330 Ω ]──►|── FPGA pin   (led[n])
                           LED
                     (anode at the resistor,
                      cathode, the short leg and the flat side, at the pin)
```

For each LED:

1. Put the LED across the middle gap or in its own column, short leg toward the pin wire.
2. Put a resistor from the `+` rail to the anode (long leg).
3. Run a jumper from the cathode (short leg) to the FPGA pin of the table.

If an LED never lights, it is probably reversed: turn it around. It does no harm.

### Buttons: active low

A button reads **low** when pressed and high when released. Each button joins its FPGA pin to GND. The design enables the FPGA's internal weak pull-up on both pins (`quartus/pins/buttons.tcl`), so no resistor is needed: the pin is held high when the button is released. The weak pull-up is about 25 kΩ, so an external 10 kΩ resistor is optional and makes the high level firmer:

```
 3.3 V (+ rail) ──[ 10 kΩ ]──┬── FPGA pin (btn1 or btn2)
                             │
                          button
                             │
 GND (- rail) ───────────────┘
```

A 4-leg button has its legs joined in pairs: place it **across the middle gap** of the breadboard so that the two sides are not shorted. Then, for each button: one leg to the `-` rail, the opposite leg (the other side of the gap) to the FPGA pin, and, if you use it, the 10 kΩ resistor from that same column to the `+` rail.

## Layout tips

- Put the eight LEDs in a row, `led[7]` on the left, so that they read as a binary number with `led[0]` on the right (as in the chapters that count).
- Put the buttons at the end of the row, `btn1` and `btn2` apart enough for two fingers.
- Use short wires and keep the jumpers to the board neat: the 8 signal wires are easy to mix up. Labeling them with tape helps.

## Testing it

Before the chapters, build and send `gates` (chapter 1, see `QUARTUS.md`). Pressing the buttons should change the six LEDs according to the gates. If nothing happens:

- LED always off: wrong pin, reversed LED, or no 3.3 V on the `+` rail.
- LED always on: the pin is not driven (the wrong file was sent), or the LED is wired to GND instead of 3.3 V.
- Buttons act inverted: the circuit expects them low when pressed; check that the button goes to GND, not to 3.3 V.
