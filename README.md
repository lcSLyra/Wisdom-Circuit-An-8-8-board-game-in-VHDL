# Wisdom Circuit · An 8×8 board game in VHDL

The **Guru** moves right along the top row. The **Disciple** starts on the bottom row and moves up at a selectable speed. If they reach the same square together, they continue to the right as a **Duo**.

The key design problem is distinguishing a meeting from a near miss. When the Disciple leaves a square just as the Guru enters it, clearing the old position would erase the Guru. The circuit keeps both players’ previous addresses so it can decide which memory writes to allow.

![Four snapshots of the 8×8 board. The players start at addresses 3 and 61, approach at 4 and 13, meet at 5 and continue together to 7.](docs/images/case-c-board.svg)

*Snapshots 1, 7, 8 and 11 from the fifth round of the [ModelSim board log](simulation/modelsim/wisdom_log.txt#L541-L685). The numbers below each board are memory addresses.*

**PSI3451 · Integrated Logic Circuit Design**  
Escola Politécnica, University of São Paulo · 2025

## How the circuit works

The [top-level design](proj/wisdom_circuit.vhd) connects the Guru and Disciple controllers to a shared [64 × 8-bit dual-port RAM](proj/mem_2port.vhd). Each byte represents one square. Addresses start at 0 in the upper-left corner and increase from left to right, so the Guru adds 1 and the Disciple subtracts 8 on each move.

| Module | Role |
| --- | --- |
| [Step counter](proj/step_counter.vhd) | Generates movement pulses. The Disciple can move at 1×, 2×, 4× or 8× the Guru’s rate. |
| [Disciple controller](proj/disc_control.vhd) | Uses a 13-state finite-state machine to select a starting position, coordinate movement and control writes. |
| [Disciple datapath](proj/disc_datapath.vhd) | Stores the current and previous positions, computes the next address and selects the byte to write. |
| [Referee](proj/referee.vhd) | Compares addresses, grants moves and signals a meeting or a close pass. |
| [Map monitor](tb/map_monitor.vhd) | Reads the board during simulation and prints one symbol per square to the log. |

The [board encoding](proj/wisdom_package.vhd) uses `0x01` for empty (`.`), `0x02` for Guru (`>`), `0x04` for Disciple (`^`) and `0x08` for Duo (`O`).

<details>
<summary><strong>Design diagrams · Control interface, state machine and datapath</strong></summary>

### Control interface

The controller selects the address source, enables the position registers and drives the RAM write enable. The datapath returns the addresses and the end-of-path flag.

![Disciple controller and datapath interface, with an original Portuguese signal key.](docs/images/disciple-interface.png)

### Disciple state machine

After `RAND` and `WRITE_RAND`, the controller waits for a step, updates its position and waits for `go_disc`. A normal move writes the new square and clears the old one. On exit, either `guru_right_behind` or `duo_formed` selects `LAST_WITH_GURU`, which suppresses the final clear. The [VHDL](proj/disc_control.vhd) includes both conditions in this branch.

![State diagram showing the random start, movement loop, write states and two exit paths.](docs/images/disciple-fsm.png)

### Disciple datapath

The [register bank](proj/reg_bank_disc.vhd) retains the old address while the ALU computes the new one. The multiplexer selects either the initial address or the ALU result.

![Register bank, ALU, initial address generator, code generator and board memory.](docs/images/disciple-datapath.png)

</details>

## ModelSim results

The [testbench](tb/tb_wisdom.vhd) runs on a 10 ns clock. The four captures below show selected intervals from a 600 µs simulation. Cases B and D use the same speed but start at different positions.

| Case | Disciple input | What to look for |
| --- | --- | --- |
| [A · Stationary](docs/images/case-a.png) | Disabled | The Guru finishes while the Disciple stays at address 62. |
| [B · Separate paths](docs/images/case-b.png) | 2× | The Disciple reaches address 5 after the Guru has advanced to 6. Both interaction flags stay low. |
| [C · Meeting](docs/images/case-c.png) | 4× | Both addresses reach 5. The board records a Duo at 5, then 6 and 7. |
| [D · Close pass](docs/images/case-d.png) | 2× | The Guru reaches 6 as the Disciple leaves it. The Guru remains on the board. |

### Case C · Meeting at address 5

Follow `DISC_ADDR` from 13 to 5 and `GURU_ADDR` from 4 to 5. Around **372 µs**, `DUO_FORMED` rises. The board snapshots at the top of this page show the resulting writes.

![ModelSim trace showing both address buses reaching 5 and DUO_FORMED rising.](docs/images/case-c.png)

<details>
<summary><strong>Case D · Why the previous address matters</strong></summary>

Around **142 µs**, `GURU_ADDR` matches `DISC_PREV_ADDR` at 6. The referee signals `GURU_RIGHT_BEHIND`. The controller leaves the square intact and the Guru advances to 7.

![ModelSim trace showing GURU_RIGHT_BEHIND as the Guru enters the square the Disciple has just left.](docs/images/case-d.png)

</details>

<details>
<summary><strong>Cases A and B · Baseline runs</strong></summary>

**A · Disciple disabled.** With `BUTTON_ENABLE` low, the initial Disciple position remains fixed throughout the round.

![ModelSim trace showing a stationary Disciple and a moving Guru.](docs/images/case-a.png)

**B · Independent movement.** Both players move, but neither `DUO_FORMED` nor `GURU_RIGHT_BEHIND` rises in this round.

![ModelSim trace with both players moving and both interaction flags low.](docs/images/case-b.png)

</details>

<details>
<summary><strong>Starting positions · 12-bit LFSR check</strong></summary>

Reset seeds the Disciple’s [linear feedback shift register](proj/lfsr.vhd) with `0xFFF`. The [address generator](proj/rand_num_disc.vhd) combines the fixed prefix `1111` with the two low bits of the register, selecting one of the four rightmost squares on the bottom row. The first ten outputs matched the reference sequence. Each address below is the candidate value before the controller samples it in `RAND`.

| Sample | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Hex | B29 | 285 | 702 | E0C | AC7 | 359 | 6B2 | F6C | A07 | 2D9 |
| Address | 61 | 61 | 62 | 60 | 63 | 61 | 62 | 60 | 63 | 61 |

![ModelSim close-up of the reset seed and the first ten LFSR values, from B29 to 2D9.](docs/images/lfsr-startup.jpg)

</details>

**Reading the traces.** ModelSim displays the six-bit Disciple address as a signed decimal. For example, `−3` represents address 61. Select unsigned decimal for `DISC_ADDR` and `DISC_PREV_ADDR` to match the board log.

## Run the RTL simulation

The original setup used **Quartus Prime Lite 18.1**, **ModelSim Intel FPGA Edition 2021.1** and **VHDL-93**, targeting a Cyclone V `5CGXFC7C7F23C8`. The RAM wrapper requires the Intel `altera_mf` simulation library.

1. Open [wisdom_circuit.qpf](final.qpf) in Quartus and configure the ModelSim executable directory under **Tools → Options → EDA Tool Options**.
2. Run **Processing → Start → Start Analysis & Elaboration**. The design top level is `wisdom_circuit`.
3. Select **Tools → Run Simulation Tool → RTL Simulation**. The [project settings](wisdom_circuit.qsf) select `tb_wisdom` and load [run_sim.txt](tb/run_sim.txt), which adds the signals and runs for 600 µs.
4. Inspect the Wave window and compare the generated `wisdom_log.txt` in the simulator working directory with the [recorded board maps](simulation/modelsim/wisdom_log.txt). To try different timings or speeds, edit the `checkWC` calls in [stimuli_wisdom.vhd](tb/stimuli_wisdom.vhd).

**Verification scope.** The original Quartus analysis and elaboration completed with 0 errors and 17 warnings. The final ModelSim run reported 0 errors and 10 warnings. The results document RTL simulation only. FPGA timing closure and on-board operation remain unverified.
