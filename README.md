# Verification of FIFO Using Class-Based SystemVerilog

A SystemVerilog minor project implementing a **32-bit x 32-entry synchronous FIFO (First-In, First-Out)** memory module and verifying it using a layered, **class-based SystemVerilog testbench**.

The RTL and verification environment have been compiled and verified using **AMD/Xilinx Vivado Simulator (`xsim v2026.1`)**.

---

## Features

- **Synchronous 32-bit × 32-entry FIFO RTL** (`fifo.sv`) with `wr_en`, `rd_en`, `full`, `empty`, and synchronous active-high `rst`.
- **Layered Class-Based Testbench**:
  - Randomized stimulus generation with constraints (`wr_en != rd_en`).
  - Virtual interface with `driver_cb` and `monitor_cb` clocking blocks and `DRIVER` / `MONITOR` modports.
  - Mailbox-based communication (`gen2drv`, `mon2scb`) across concurrent components (`fork ... join_none`).
  - Reference-queue scoreboard verifying FIFO data integrity and empty-read handling.

---

## Project Structure

| File | Component | Description |
| :--- | :--- | :--- |
| [`fifo.sv`](fifo.sv) | DUT (`fifo`) | 32-bit × 32-entry synchronous FIFO RTL with `full`/`empty` flags and `count` tracking. |
| [`interface.sv`](interface.sv) | Interface (`fifo_intf`) | Connects DUT and testbench with `driver_cb` and `monitor_cb` clocking blocks and `DRIVER`/`MONITOR` modports. |
| [`Transaction.sv`](Transaction.sv) | Transaction (`transaction`) | Defines randomized fields (`data_in`, `wr_en`, `rd_en`) with constraint `wr_en != rd_en`, plus observed fields (`data_op`, `full`, `empty`). |
| [`generator.sv`](generator.sv) | Generator (`generator`) | Randomizes `transaction` objects `repeat_count` times and sends them to `driver` via `gen2drv` mailbox. |
| [`driver.sv`](driver.sv) | Driver (`driver`) | Handles reset synchronization and drives write/read transactions onto `fifo_intf` via `DRIVER` modport. |
| [`monitor.sv`](monitor.sv) | Monitor (`monitor`) | Samples bus transactions via `MONITOR` modport and forwards them to `scoreboard` via `mon2scb` mailbox. |
| [`scoreboard.sv`](scoreboard.sv) | Scoreboard (`scoreboard`) | Models a 32-bit reference FIFO queue (`ref_q[$]`) and checks read data (`PASS`/`FAIL`) and status flags. |
| [`environment.sv`](environment.sv) | Environment (`environment`) | Instantiates and connects all testbench components and runs `pre_test()`, `test()`, and `post_test()`. |
| [`test.sv`](test.sv) | Test (`test`) | Program block that configures `env.gen.repeat_count = 10` and invokes `env.run()`. |
| [`testbench_top.sv`](testbench_top.sv) | Top Module (`tb_top`) | Generates `clk` (10 ns period) and `rst`, and instantiates `fifo_intf`, `test`, and `fifo` DUT. |

---

## Testbench Architecture

```text
+-------------------------------------------------------------------+
|                           tb_top                                  |
|  +-------------+          +-------------+        +-------------+  |
|  | Clock & Rst |--------->|  fifo_intf  |<------>|  fifo (DUT) |  |
|  +-------------+          +------+------+        +-------------+  |
|                                  ^                                |
|                                  | virtual interface              |
|  +-------------------------------+-----------------------------+  |
|  |                     test / environment                      |  |
|  |                                                             |  |
|  |  +-----------+  gen2drv   +--------+                        |  |
|  |  | generator |===========>| driver |----+                   |  |
|  |  +-----------+  mailbox   +--------+    |                   |  |
|  |                                         v                   |  |
|  |                                   (fifo_intf)               |  |
|  |                                         |                   |  |
|  |  +------------+  mon2scb  +---------+   |                   |  |
|  |  | scoreboard |<==========| monitor |<--+                   |  |
|  |  +------------+  mailbox  +---------+                       |  |
|  +-------------------------------------------------------------+  |
+-------------------------------------------------------------------+
```

---

## How to Run Simulation

### AMD/Xilinx Vivado (`xsim`)

#### Option 1: Vivado GUI
1. Open **Vivado** and create a new RTL project.
2. Add `fifo.sv` as a Design Source (and the remaining `.sv` files as Simulation Sources), or add all `.sv` files as Simulation Sources.
3. Set `tb_top` (`testbench_top.sv`) as the simulation top module.
4. Click **Run Simulation → Run Behavioral Simulation**.

#### Option 2: Command Line (`xvlog` / `xelab` / `xsim`)
From the repository root (adjust the Vivado path to match your installation):
```powershell
xvlog -sv interface.sv fifo.sv test.sv testbench_top.sv
xelab tb_top -s tb_top_sim -debug typical
xsim tb_top_sim -runall
```

### QuestaSim / ModelSim
```sh
vlog +acc interface.sv fifo.sv test.sv testbench_top.sv
vsim -c tb_top -do "run -all; quit"
```

---

## Sample Simulation Output (Vivado `xsim v2026.1`)

```text
resetting
done resetting
no: of transactions = 0
	 [MON] RD_EN = 1 	 DATA OUT = 0
	 read enable = 1 	 data output = 0
no: of transactions = 1
[SCB] READ ignored (FIFO empty)
[SCB] fifo is empty
...
	 [MON] WR_EN = 1 	 DATA IN = ed704f37
	 write enable = 1 	 data input = ed704f37
	 [MON] WR_EN = 1 	 DATA IN = b8ed9764
	 write enable = 1 	 data input = b8ed9764
...
	 [MON] RD_EN = 1 	 DATA OUT = ed704f37
[SCB] PASS: expected=ed704f37 actual=ed704f37
	 [MON] RD_EN = 1 	 DATA OUT = b8ed9764
[SCB] PASS: expected=b8ed9764 actual=b8ed9764
...
$finish called at time : 275 ns
```
