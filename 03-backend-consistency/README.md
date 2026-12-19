# CPU vs OpenCL backend consistency

**Why:** I don't have an NVIDIA GPU, so I wanted to check whether I could still test
gprMax's GPU-style code path on my laptop. OpenCL can run on a CPU through PoCL, so I
compared the OpenCL backend with the normal CPU backend.

**Question:** Does gprMax's OpenCL backend give the same results as the CPU backend?

**Environment:** Windows 11, WSL2 Ubuntu, AMD Ryzen 7 5800H, Python 3.12,
gprMax 4 from source (master at 93d2c2ba), PoCL 7.2 as the OpenCL runtime.

**How:** I ran two 2D models on the CPU and on OpenCL, in single and double precision:
- `simple`: the `examples/gpr/basic/cylinder_Ascan_2D.in` example
- `lossy`: the same model with the half-space conductivity changed from 0 to 0.01 S/m

I compared all six field components at the receiver with `compare_backends.py`.
To reproduce: `./run_backends.sh simple lossy`

**Result** (full table in `results.txt`):

| Model | Precision | Max relative difference (Ez, Hx, Hy) |
|---|---|---|
| simple | single | 1.4e-6 to 2.8e-6 |
| simple | double | 1.9e-15 to 2.4e-15 |
| lossy | single | 1.5e-6 to 3.2e-6 |
| lossy | double | 1.6e-15 to 3.4e-15 |

Ex, Ey and Hz are exactly zero in both backends, as expected for a 2D TMz model.

**What it means:** The differences shrink by about 1e9 from single to double precision.
That matches the size of floating-point rounding (about 1e-7 in single, 2e-16 in double),
so the remaining differences are rounding, not a difference in the physics. The two
backends agree on these models.

**What I learned:** gprMax uses single precision by default; `-cpu_precision double`
and `-gpu_precision double` switch it. A double-precision comparison is a good way to
tell rounding apart from a real bug.

**Limits / next steps:**
- 2D models with one receiver only
- OpenCL tested on PoCL (CPU), not on a real GPU
- Not yet run: the 3D dispersive soil model (`soil3d`, with fixed fractal seeds 42/43)
