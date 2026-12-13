# QNN-EDA: Hybrid Classical-Quantum Physical Design Flow for MOS 6502

An advanced, end-to-end ASIC Physical Design and Verification framework that integrates **Quantum Neural Networks (QNN)** and **Variational Quantum Circuits (VQC)** to replace/augment traditional NP-hard physical design optimization algorithms. 

The target design is a simplified **MOS 6502 8-Bit Microprocessor Core** mapped to the **SkyWater 130nm PDK** (and compatible with the **ASAP7 7nm Predictive PDK**).

---

## 🚀 Key Framework Features

* **Quantum Neural Network (QNN) Engine (`qnn_engine.py`)**:
  * **QAOA Placer**: Uses the Quantum Approximate Optimization Algorithm (QAOA) to solve macro-placement problems by framing cell placement as quadratic unconstrained binary optimization (QUBO).
  * **QCNN Congestion Predictor**: A Quantum Convolutional Neural Network (QCNN) that predicts routing congestion hot spots on the layout grid.
  * **VQE CTS Skew Minimizer**: Utilizes the Variational Quantum Eigensolver (VQE) to optimize the clock buffer tree size/skew.
* **Classical EDA Tool Suite Integration**:
  * **Logic Synthesis**: [Yosys](https://github.com/YosysHQ/yosys) + SkyWater 130nm Standard Cells.
  * **Static Timing Analysis (STA)**: [OpenSTA](https://github.com/The-OpenROAD-Project/OpenSTA) with target timing constraints (500 MHz).
  * **Functional & SPICE Simulation**: [Icarus Verilog](http://iverilog.icarus.com/) and [Ngspice CMOS transient analysis](http://ngspice.sourceforge.net/).
  * **DRC / LVS Verification**: [Magic VLSI](http://opencircuitdesign.com/magic/) for Design Rule Checking and [Netgen](http://opencircuitdesign.com/netgen/) for Layout vs. Schematic comparison.
* **Interactive Web GUI Dashboard**:
  * Fully interactive control panel showing the status of each stage in real-time.
  * Responsive, live-rendering HTML5 Canvas representing the **GDS Die Layout Overview** (with cell density maps) and **Zoomed Detail View** (standard cells and multi-layer routing).

---

## 📂 Project Directory Structure

```text
├── mos6502_core.v        # CPU Core RTL Design (8-bit Datapath, Control Logic, ROM)
├── qnn_engine.py         # Quantum machine learning optimization engine (Qiskit based)
├── eda_dashboard.py      # Flask-based orchestration dashboard and REST API server
├── run_verification.sh   # Bash driver script for all EDA synthesis, simulation, and check steps
├── run_drc_lvs.tcl       # Magic DRC + Netgen LVS automated batch verification script
├── synth.ys              # Yosys synthesis execution script
├── sta.tcl               # OpenSTA timing analysis verification script
├── constraints.sdc       # Timing constraints (SDC format)
├── clk_buffer_sim.sp     # Ngspice clock buffer transient simulation netlist
├── Dockerfile            # Container definition containing the full EDA toolchain & PDKs
├── docker-compose.yml    # Compose file for mounting workdir and launching the dashboard
├── templates/
│   └── dashboard.html    # Premium UI dashboard web page (CSS glassmorphism, responsive canvas)
└── outputs/              # Unified outputs directory (Auto-created on first run)
    ├── synthesis/        # Mapped gate-level netlists (.v, .json, .blif) & Yosys logs
    ├── timing/           # OpenSTA timing report checks and logs
    ├── sim/              # Digital (Icarus) and Analog (Ngspice) log/trace files
    ├── drc/              # Magic DRC rule check reports & logs
    └── lvs/              # Extracted SPICE netlists & Netgen LVS match reports
```

---

## 🛠️ Quick Start

### Option 1: Docker (Recommended)
This runs the full EDA toolchain, PDK models, and dashboard server in a pre-configured Ubuntu container:
```bash
# Build and start the container service
docker-compose up --build
```
Once started, open your web browser and navigate to **`http://localhost:5000`**.

### Option 2: Local Run (Mock / Developer Mode)
If you don't have classical EDA tools (Magic, Yosys, Netgen, OpenROAD) installed locally, the server automatically detects this and falls back to **Interactive Developer Mode**, generating realistic physical layouts, timing paths, and waveforms for simulation and exploration.

1. **Install Flask**:
   ```bash
   pip install flask
   ```
2. **Launch Dashboard**:
   ```bash
   python eda_dashboard.py
   ```
This will automatically launch the dashboard in your default browser at `http://127.0.0.1:5000`.

---

## 🔍 Verification & EDA Output Flow

The unified `outputs/` directory serves as the centralized repository for all generated artifacts. During flow execution (either via the GUI dashboard or by executing `./run_verification.sh`), the following outputs are generated:

* **Logic Netlists**: Mapped gate-level Verilog to SkyWater standard cells at `outputs/synthesis/mos6502_synth.v`.
* **DRC Reports**: Rule violations exported to `outputs/drc/drc_report.txt`.
* **LVS Reports**: Layout vs. Schematic comparison metrics at `outputs/lvs/lvs_report.txt`.
* **Timing Slacks**: Setup and hold calculations printed to `outputs/timing/setup_timing.rpt`.
* **Clock Delays**: Chain propagation delays exported to `outputs/sim/ngspice.log`.

---

## 🎨 Premium Dashboard UI

The interactive dashboard uses modern aesthetics (glassmorphic dark UI, grid-based card layout, and vibrant status micro-animations) to present complex EDA flow metrics:
1. **Interactive Control Console**: Run individual toolchains or trigger the complete flow with a single click.
2. **Die Layout Visualizer**: Deterministically renders the ASIC die overview showing cell density, power rings, macro placement, and zoomed-in standard cell tracks with routing layers (Metal1 - Metal4).
3. **Diagnostics & Console Log**: Real-time terminal console output streaming logs directly from active background compiler processes.

---

## Author & Research Attribution

- **Researcher:** **Dr. Pavithra Guru R** (Dr. R. Pavithra Guru), Assistant Professor, Department of Computing Technologies, **SRM Institute of Science and Technology (SRMIST)**, Kattankulathur, Chennai, Tamil Nadu, India
- **Domain:** VLSI Physical Design Research (India & Tamil Nadu) — Circuit Partitioning, Floorplanning, Placement, Clock-Tree & Timing Optimization, Yield Modeling, and ML/QML for EDA
- **Research Hub & Publications:** https://pavithraguru.vercel.app/vlsi-physical-design-research-india-tamil-nadu/
- **Portfolio:** https://pavithraguru.vercel.app/ | **ORCID:** [0000-0003-2403-1728](https://orcid.org/0000-0003-2403-1728) | **Google Scholar:** [Profile](https://scholar.google.com/citations?user=0v-KulYAAAAJ&hl=en) | **SRMIST:** [Faculty Profile](https://www.srmist.edu.in/faculty/dr-pavithra-guru/)
