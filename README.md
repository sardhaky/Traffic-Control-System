# FPGA-Based Traffic Light Controller with Priority System

Verilog implementation of a traffic light controller targeting the **Basys3 (Artix-7 XC7A35T)** FPGA board, developed and simulated in Vivado.

---

## Features

- 8-state Moore FSM controlling two intersections (NS / EW)
- **Emergency vehicle preemption** — all-red hold until cleared
- **Pedestrian crossing phase** — latched request, served at next safe transition
- **Dense traffic extension** — extra green time for congested directions
- Multiplexed 4-digit 7-segment display showing state, countdown timer, and status
- Full self-checking testbench with 8 test cases (0 errors)

---

## Project Structure

```
traffic_light/
├── rtl/
│   ├── clk_divider.v         100 MHz → 1 Hz (FSM) + 500 Hz (display mux)
│   ├── traffic_light_fsm.v   8-state Moore FSM with priority logic
│   ├── seg7_driver.v         Multiplexed 4-digit 7-segment driver
│   └── traffic_light_top.v   Top-level wrapper (Basys3 port map)
├── sim/
│   └── tb_traffic_light.v    Self-checking testbench
├── constraints/
│   └── traffic_light.xdc     Basys3 XDC pin constraints
└── tcl/
    ├── run_vivado.tcl         Full flow: sim → synth → impl → bitstream
    └── sim_only.tcl           Simulation only
```

---

## FSM States

| State # | Name        | NS Light | EW Light | Duration |
|---------|-------------|----------|----------|----------|
| 0       | EMERGENCY   | 🔴 Red   | 🔴 Red   | Hold until cleared |
| 1       | NS_GREEN    | 🟢 Green | 🔴 Red   | 10s |
| 2       | NS_YELLOW   | 🟡 Yellow| 🔴 Red   | 3s  |
| 3       | NS_DENSE    | 🟢 Green | 🔴 Red   | +5s (dense traffic extension) |
| 4       | EW_GREEN    | 🔴 Red   | 🟢 Green | 10s |
| 5       | EW_YELLOW   | 🔴 Red   | 🟡 Yellow| 3s  |
| 6       | EW_DENSE    | 🔴 Red   | 🟢 Green | +5s (dense traffic extension) |
| 7       | PEDESTRIAN  | 🔴 Red   | 🔴 Red   | 8s (walk signal active) |

### Priority Hierarchy (highest → lowest)
1. **Emergency** — preempts any state instantly
2. **Pedestrian** — latched, served at next yellow → red transition
3. **Dense traffic** — extends current green before yellow
4. **Normal** — standard timed cycle

---

## Basys3 Pin Map

### Inputs

| Signal      | Switch | Description              |
|-------------|--------|--------------------------|
| `emergency` | SW0    | Emergency vehicle present |
| `ped_req`   | SW1    | Pedestrian crossing request |
| `dense_ns`  | SW2    | NS direction congested   |
| `dense_ew`  | SW3    | EW direction congested   |
| `rst`       | btnC   | Synchronous reset        |

### LED Outputs

| LED  | Signal     | Description       |
|------|------------|-------------------|
| LD7  | NS Red     | NS red light      |
| LD6  | NS Yellow  | NS yellow light   |
| LD5  | NS Green   | NS green light    |
| LD4  | EW Red     | EW red light      |
| LD3  | EW Yellow  | EW yellow light   |
| LD2  | EW Green   | EW green light    |
| LD1  | Ped Walk   | Pedestrian walk signal |
| LD0  | Emergency  | Emergency active indicator |

### 7-Segment Display

| Digit | Shows         |
|-------|---------------|
| 3 (left) | Current state number (0–7) |
| 2     | Timer tens digit |
| 1     | Timer units digit |
| 0 (right) | Status: `E`=emergency, `P`=ped walk, `d`=dense, `-`=normal |

---

## Running in Vivado

### Simulation Only
```bash
vivado -mode batch -source tcl/sim_only.tcl
```
Or from the Vivado GUI:
1. Open project
2. Flow Navigator → **Run Simulation** → **Run Behavioral Simulation**
3. Add signals from the Scope/Objects panel and hit **Run All (F3)**

### Full Flow (Sim → Synth → Implementation)
```bash
vivado -mode batch -source tcl/run_vivado.tcl
```
Or from the Vivado GUI:
1. Flow Navigator → **Run Synthesis**
2. Flow Navigator → **Run Implementation**
3. Check reports in `vivado_proj/reports/`

---

## Simulation Results

All 8 test cases pass with 0 errors:

| Test | Scenario | Result |
|------|----------|--------|
| 1 | Reset → NS_GREEN | ✅ PASS |
| 2 | NS_GREEN → NS_YELLOW (10s) | ✅ PASS |
| 3 | NS_YELLOW → EW_GREEN (3s) | ✅ PASS |
| 4 | Emergency preemption (all-red hold) | ✅ PASS |
| 5 | Pedestrian crossing phase | ✅ PASS |
| 6 | Dense NS traffic extension | ✅ PASS |
| 7 | Dense EW traffic extension | ✅ PASS |
| 8 | Emergency overrides ped + dense | ✅ PASS |

---

## Target Device

| Field | Value |
|-------|-------|
| Board | Digilent Basys3 |
| FPGA  | Xilinx Artix-7 XC7A35T |
| Package | CPG236 |
| Speed Grade | -1 |
| Clock | 100 MHz on-board oscillator |
