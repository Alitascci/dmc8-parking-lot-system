# Parking Lot Occupancy System (Two DMC8 Processors)

Final project for **Microprocessors and Microcontrollers**. Two DMC8 microcomputers, simulated in DEEDS and programmed in DMC8 Assembly, run a 9-space parking lot.

- **GATE processor** (labelled `KAPI` in the circuit) reads the ENTRY (`GIRIS`) and EXIT (`CIKIS`) push-buttons and keeps the car count between 0 and 9.
- **SIGN processor** (labelled `TABELA`) receives the count, shows the free spaces (9 − count) on a 7-segment display (`BOS_YER`) and sets the FULL indicator (`DOLU`) when no space is left.

Techniques used: **bidirectional handshake** (Strobe + BUSY lines) and **polling**.
Reference: Donzellini et al., Chapter 4, section 4.1.2 (bidirectional handshake example).

## Files

| File | Content |
| --- | --- |
| `Otopark.pbs` | Hardware design: DEEDS d-DcS circuit with both processors and all devices |
| `Kapi.mc8` | DEEDS d-McE project of the GATE processor (Assembly source inside) |
| `Tabela.mc8` | DEEDS d-McE project of the SIGN processor (Assembly source inside) |
| `Kapi.asm` | GATE Assembly source as plain text |
| `Tabela.asm` | SIGN Assembly source as plain text |
| `Report.pdf` / `Report.docx` | Project report |
| `README.md` | This file |

## Requirements

- Windows with **DEEDS** (Digital Electronics Deeds) installed: https://www.digitalelectronicsdeeds.com/downloads.html

## How to run

1. Download or clone this folder and keep all files **in the same folder**.
2. Double-click `Otopark.pbs`. It opens in the DEEDS Digital Circuit Simulator (d-DcS).
3. Check the two processors: the left one must show `Project: "Kapi.mc8"`, the right one `Project: "Tabela.mc8"`.
   If not, double-click the processor, press **Load Project...**, choose the matching `.mc8` file and press the green tick.
4. Start the simulation with the blue **▷** (Start Simulation) button.
5. In the bottom bar, move the speed slider to the **maximum** and switch on clock pulsing (the **⊓⊔** button).
6. Wait a moment: the `BOS_YER` display shows **9** (empty lot).
7. Hold **GIRIS** for about half a second to add a car, or **CIKIS** to remove one.

## Expected behaviour

| Action | Display `BOS_YER` | `DOLU` |
| --- | --- | --- |
| Start | 9 | 0 |
| GIRIS × 3 | 6 | 0 |
| GIRIS until 9 cars | 0 | 1 |
| GIRIS when full | stays 0 | 1 |
| CIKIS once | 1 | 0 |
| CIKIS when empty | stays 9 | 0 |

## Editing the code

Open `Kapi.mc8` or `Tabela.mc8` in DEEDS (d-McE), edit the code, assemble with **Project → Assemble** (Ctrl+F9) and save. Then reload the project into the matching processor in `Otopark.pbs` with **Load Project...**.

## Port map

| Processor | Port | Bits | Connected to |
| --- | --- | --- | --- |
| GATE | IC (02h) | 0 / 1 / 2–7 | GIRIS / CIKIS / logic '0' |
| GATE | OB (01h) | 0–7 | data bus → SIGN IB |
| GATE | OA (00h) | 0 | Strobe → SIGN IA bit 0 |
| GATE | IA (00h) | 7 | BUSY ← SIGN OB bit 0 |
| SIGN | OA (00h) | 0–7 | OUT LEDs (received byte) |
| SIGN | OC (02h) | 0–3 | `BOS_YER` 7-segment display |
| SIGN | OD (03h) | 0 | `DOLU` indicator |
