"""Compare gprMax receiver outputs between the CPU and OpenCL backends."""
import sys
from pathlib import Path

import h5py
import numpy as np

COMPONENTS = ["Ex", "Ey", "Ez", "Hx", "Hy", "Hz"]


def load(path):
    with h5py.File(path, "r") as f:
        return {c: f[f"rxs/rx1/{c}"][:].astype(np.float64) for c in COMPONENTS}


def main(models):
    print(f"{'model':<10} {'precision':<9} {'component':<9} {'max |cpu|':>12} {'max diff':>12} {'relative':>12}")
    for model in models:
        for prec in ("single", "double"):
            cpu_file = Path(f"{model}_cpu_{prec}.h5")
            ocl_file = Path(f"{model}_opencl_{prec}.h5")
            if not (cpu_file.exists() and ocl_file.exists()):
                print(f"{model:<10} {prec:<9} (missing output, check the logs)")
                continue
            cpu, ocl = load(cpu_file), load(ocl_file)
            for c in COMPONENTS:
                scale = np.max(np.abs(cpu[c]))
                diff = np.max(np.abs(cpu[c] - ocl[c]))
                if scale == 0:
                    rel = "n/a (zero)"
                else:
                    rel = f"{diff / scale:.3e}"
                print(f"{model:<10} {prec:<9} {c:<9} {scale:12.4e} {diff:12.4e} {rel:>12}")


if __name__ == "__main__":
    main(sys.argv[1:] or ["simple", "lossy", "soil3d"])
