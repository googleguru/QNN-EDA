* ===========================================================================
* File        : clk_buffer_sim.sp
* Title       : MOS 6502 Clock Buffer Chain Transient Analysis
* Description : 4-stage CMOS inverter clock buffer chain driven by a
*               500 MHz square-wave clock. Generic 130nm BSIM3v3 models.
*               Transient analysis with rise-time, fall-time, and
*               propagation-delay measurements at each buffer stage.
* ===========================================================================

* -------------------------------------------------------------------
* Supply voltage
* -------------------------------------------------------------------
.param VDD_VAL = 1.8

Vdd  vdd  0  DC  {VDD_VAL}
Vss  vss  0  DC  0

* -------------------------------------------------------------------
* Generic BSIM3v3 (Level 49) MOSFET models – typical 130 nm
* -------------------------------------------------------------------
.model nch nmos level=49
+ version=3.3
+ tnom=27           toxe=9e-9        toxp=7e-9        toxm=9e-9
+ tox=9e-9
+ vth0=0.4          k1=0.5           k2=-0.1          k3=80
+ dvt0=0            dvt1=0           dvt2=0
+ nlx=1.74e-7       w0=0
+ k3b=0.6
+ vsat=1.5e5        ua=2.0e-9        ub=2.3e-18       uc=-4.6e-11
+ rdsw=200          prwb=0           prwg=0           wr=1
+ u0=300            a0=1.0           ags=0.2
+ a1=0              a2=1             b0=0              b1=0
+ voff=-0.1         nfactor=1.5      cit=0
+ cdsc=0            cdscb=0          cdscd=0
+ eta0=0.08         etab=-0.07       dsub=0.56
+ pclm=1.3          pdiblc1=0.39     pdiblc2=0.0086
+ pdiblcb=-0.1      drout=0.56       pscbe1=4.24e8
+ pscbe2=1e-5       pvag=0.1         delta=0.01
+ alpha0=0          beta0=30
+ kt1=-0.11         kt1l=0           kt2=0.022        ute=-1.5
+ ua1=4.31e-9       ub1=-7.61e-18    uc1=-5.6e-11
+ at=3.3e4          prt=0
+ cgso=2.56e-10     cgdo=2.56e-10    cgbo=0
+ cgdl=0            cgsl=0
+ ckappa=0.6
+ cf=0              clc=1e-7         cle=0.6
+ dlc=0             dwc=0

.model pch pmos level=49
+ version=3.3
+ tnom=27           toxe=9e-9        toxp=7e-9        toxm=9e-9
+ tox=9e-9
+ vth0=-0.4         k1=0.5           k2=-0.1          k3=80
+ dvt0=0            dvt1=0           dvt2=0
+ nlx=1.74e-7       w0=0
+ k3b=0.6
+ vsat=1.3e5        ua=2.0e-9        ub=2.3e-18       uc=-4.6e-11
+ rdsw=400          prwb=0           prwg=0           wr=1
+ u0=100            a0=1.0           ags=0.2
+ a1=0              a2=1             b0=0              b1=0
+ voff=-0.1         nfactor=1.5      cit=0
+ cdsc=0            cdscb=0          cdscd=0
+ eta0=0.08         etab=-0.07       dsub=0.56
+ pclm=1.3          pdiblc1=0.39     pdiblc2=0.0086
+ pdiblcb=-0.1      drout=0.56       pscbe1=4.24e8
+ pscbe2=1e-5       pvag=0.1         delta=0.01
+ alpha0=0          beta0=30
+ kt1=-0.11         kt1l=0           kt2=0.022        ute=-1.5
+ ua1=4.31e-9       ub1=-7.61e-18    uc1=-5.6e-11
+ at=3.3e4          prt=0
+ cgso=2.56e-10     cgdo=2.56e-10    cgbo=0
+ cgdl=0            cgsl=0
+ ckappa=0.6
+ cf=0              clc=1e-7         cle=0.6
+ dlc=0             dwc=0

* -------------------------------------------------------------------
* CMOS Inverter Sub-circuit
*   Ports: IN  OUT  VDD  VSS
* -------------------------------------------------------------------
.subckt inv in out vdd_pin vss_pin
*          drain   gate   source   body
Mp  out     in     vdd_pin  vdd_pin  pch  W=1u  L=130n
Mn  out     in     vss_pin  vss_pin  nch  W=0.5u L=130n
* Load capacitance (approximate wire + gate cap of next stage)
Cload  out  0  5f
.ends inv

* -------------------------------------------------------------------
* 500 MHz Clock Source (PULSE)
*   Vlo=0  Vhi=1.8V  Td=0  Tr=50ps  Tf=50ps  Pw=1ns  Per=2ns
* -------------------------------------------------------------------
Vclk  clk_in  0  PULSE(0 1.8 0 50p 50p 1n 2n)

* -------------------------------------------------------------------
* 4-Stage Clock Buffer Chain
* -------------------------------------------------------------------
X1  clk_in   buf1_out  vdd  vss  inv
X2  buf1_out buf2_out  vdd  vss  inv
X3  buf2_out buf3_out  vdd  vss  inv
X4  buf3_out buf4_out  vdd  vss  inv

* -------------------------------------------------------------------
* Transient Analysis:  step = 10 ps, stop = 20 ns
* -------------------------------------------------------------------
.tran 10p 20n

* -------------------------------------------------------------------
* Measurements – Rise time, Fall time, Propagation delay
* (50%-threshold crossing based)
* -------------------------------------------------------------------
.param VMID = {VDD_VAL/2}

* -- Stage 1 --
.meas tran trise_buf1  TRIG v(buf1_out) VAL={VMID} RISE=2 TD=2n
+                      TARG v(buf1_out) VAL={VMID} RISE=3 TD=2n
.meas tran tfall_buf1  TRIG v(buf1_out) VAL={VMID} FALL=2 TD=2n
+                      TARG v(buf1_out) VAL={VMID} FALL=3 TD=2n
.meas tran tpd_buf1    TRIG v(clk_in)   VAL={VMID} RISE=2 TD=2n
+                      TARG v(buf1_out)  VAL={VMID} FALL=2 TD=2n

* -- Stage 2 --
.meas tran trise_buf2  TRIG v(buf2_out) VAL={VMID} RISE=2 TD=2n
+                      TARG v(buf2_out) VAL={VMID} RISE=3 TD=2n
.meas tran tfall_buf2  TRIG v(buf2_out) VAL={VMID} FALL=2 TD=2n
+                      TARG v(buf2_out) VAL={VMID} FALL=3 TD=2n
.meas tran tpd_buf2    TRIG v(buf1_out) VAL={VMID} RISE=2 TD=2n
+                      TARG v(buf2_out)  VAL={VMID} FALL=2 TD=2n

* -- Stage 3 --
.meas tran trise_buf3  TRIG v(buf3_out) VAL={VMID} RISE=2 TD=2n
+                      TARG v(buf3_out) VAL={VMID} RISE=3 TD=2n
.meas tran tfall_buf3  TRIG v(buf3_out) VAL={VMID} FALL=2 TD=2n
+                      TARG v(buf3_out) VAL={VMID} FALL=3 TD=2n
.meas tran tpd_buf3    TRIG v(buf2_out) VAL={VMID} RISE=2 TD=2n
+                      TARG v(buf3_out)  VAL={VMID} FALL=2 TD=2n

* -- Stage 4 --
.meas tran trise_buf4  TRIG v(buf4_out) VAL={VMID} RISE=2 TD=2n
+                      TARG v(buf4_out) VAL={VMID} RISE=3 TD=2n
.meas tran tfall_buf4  TRIG v(buf4_out) VAL={VMID} FALL=2 TD=2n
+                      TARG v(buf4_out) VAL={VMID} FALL=3 TD=2n
.meas tran tpd_buf4    TRIG v(buf3_out) VAL={VMID} RISE=2 TD=2n
+                      TARG v(buf4_out)  VAL={VMID} FALL=2 TD=2n

* -------------------------------------------------------------------
* Ngspice interactive control block
* -------------------------------------------------------------------
.control
    run

    echo "=============================================="
    echo " Clock Buffer Chain – Measurement Results"
    echo "=============================================="

    echo ""
    echo "--- Stage 1 (clk_in -> buf1_out) ---"
    print trise_buf1
    print tfall_buf1
    print tpd_buf1

    echo ""
    echo "--- Stage 2 (buf1_out -> buf2_out) ---"
    print trise_buf2
    print tfall_buf2
    print tpd_buf2

    echo ""
    echo "--- Stage 3 (buf2_out -> buf3_out) ---"
    print trise_buf3
    print tfall_buf3
    print tpd_buf3

    echo ""
    echo "--- Stage 4 (buf3_out -> buf4_out) ---"
    print trise_buf4
    print tfall_buf4
    print tpd_buf4

    echo ""
    echo "=============================================="

    * Save waveform data to file
    wrdata clk_buffer_results.txt v(clk_in) v(buf1_out) v(buf2_out) v(buf3_out) v(buf4_out)

    echo "Waveform data written to clk_buffer_results.txt"

    quit
.endc

.end
