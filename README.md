cat > ~/gprmax-practice/README.md <<'EOF'
# gprMax practice

My experiments while learning [gprMax](https://github.com/gprMax/gprMax), open-source
FDTD software for simulating ground penetrating radar (GPR).

I'm a geological technology graduate (IIT Roorkee), preparing to contribute to gprMax.
Setup: gprMax 4 built from source on WSL2 Ubuntu (Windows 11).

| Folder | What it is |
|---|---|
| [01-cavity](01-cavity) | Air-filled cavity in limestone: predicted vs simulated echo time |
| [02-input-validation](02-input-validation) | Testing invalid inputs; led to gprMax issue #1095 and fix PR #1104 |
| [03-backend-consistency](03-backend-consistency) | CPU vs OpenCL results agree to rounding precision |

Simulation outputs (.h5) aren't included; rerun the .in files to regenerate them.
EOF
