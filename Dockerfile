# ===========================================================================
# Unified EDA-QNN Docker Environment
# Packages: OpenLane, Yosys, OpenSTA, Magic, Netgen, KLayout,
#           Icarus Verilog, Verilator, Ngspice, Python QNN Stack
# ===========================================================================
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Etc/UTC

# ---------------------------------------------------------------------------
# System Dependencies
# ---------------------------------------------------------------------------
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    cmake \
    curl \
    git \
    gnupg \
    libffi-dev \
    libssl-dev \
    lsb-release \
    python3 \
    python3-dev \
    python3-pip \
    python3-setuptools \
    python3-venv \
    software-properties-common \
    tcl \
    tcl-dev \
    tcllib \
    tk \
    tk-dev \
    wget \
    && rm -rf /var/lib/apt/lists/*

# ---------------------------------------------------------------------------
# EDA Tools Installation
# ---------------------------------------------------------------------------

# Yosys (Logic Synthesis)
RUN apt-get update && apt-get install -y --no-install-recommends yosys \
    && rm -rf /var/lib/apt/lists/*

# Icarus Verilog (Digital Simulation)
RUN apt-get update && apt-get install -y --no-install-recommends iverilog \
    && rm -rf /var/lib/apt/lists/*

# Verilator (Cycle-Accurate Simulation)
RUN apt-get update && apt-get install -y --no-install-recommends verilator \
    && rm -rf /var/lib/apt/lists/*

# Ngspice (Analog / Mixed-Signal SPICE Simulation)
RUN apt-get update && apt-get install -y --no-install-recommends ngspice \
    && rm -rf /var/lib/apt/lists/*

# Magic VLSI (Layout, DRC)
RUN apt-get update && apt-get install -y --no-install-recommends \
    magic \
    && rm -rf /var/lib/apt/lists/*

# Netgen (LVS)
RUN apt-get update && apt-get install -y --no-install-recommends \
    netgen-lvs \
    && rm -rf /var/lib/apt/lists/*

# KLayout (GDSII Viewer / DRC) - headless mode
RUN apt-get update && apt-get install -y --no-install-recommends \
    klayout \
    && rm -rf /var/lib/apt/lists/*

# OpenSTA (Static Timing Analysis) - build from source
RUN cd /tmp && \
    git clone --depth 1 https://github.com/The-OpenROAD-Project/OpenSTA.git && \
    cd OpenSTA && \
    mkdir build && cd build && \
    cmake .. && \
    make -j$(nproc) && \
    make install && \
    cd / && rm -rf /tmp/OpenSTA

# ---------------------------------------------------------------------------
# SkyWater 130nm PDK (open source)
# ---------------------------------------------------------------------------
RUN mkdir -p /pdk && cd /pdk && \
    git clone --depth 1 https://github.com/google/skywater-pdk-libs-sky130_fd_sc_hd.git sky130_fd_sc_hd

ENV PDK_ROOT=/pdk
ENV SKY130_LIB=/pdk/sky130_fd_sc_hd

# Copy the liberty file to a convenient location
RUN find /pdk -name "*.lib" -path "*tt_025C_1v80*" | head -1 | \
    xargs -I{} cp {} /pdk/sky130_fd_sc_hd__tt_025C_1v80.lib 2>/dev/null; true

# ---------------------------------------------------------------------------
# Python ML/Quantum Stack
# ---------------------------------------------------------------------------
RUN pip3 install --no-cache-dir --upgrade pip && \
    pip3 install --no-cache-dir \
    flask \
    numpy \
    torch --index-url https://download.pytorch.org/whl/cpu \
    qiskit \
    pennylane

# ---------------------------------------------------------------------------
# Workspace Setup
# ---------------------------------------------------------------------------
ENV DESIGN_DIR=/workspace
WORKDIR /workspace

# Expose the dashboard port
EXPOSE 5000

# Default: launch the EDA dashboard
CMD ["python3", "eda_dashboard.py"]
