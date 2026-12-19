#!/bin/bash
# Run each model on CPU and OpenCL, in single and double precision.
# Usage: ./run_backends.sh simple lossy        (or add soil3d, which is slower)
set -u
EX=~/gprMax-v4-src/examples/gpr
models=("$@"); [ ${#models[@]} -eq 0 ] && models=(simple lossy)

make_inputs() {
  grep -v '^#geometry_view' "$EX/basic/cylinder_Ascan_2D.in" > simple.in
  sed 's/^#material: 6 0 1 0 half_space/#material: 6 0.01 1 0 half_space/' simple.in > lossy.in
  grep -v '^#geometry_view' "$EX/materials/heterogeneous_soil.in" \
    | sed -e 's/^\(#fractal_box: .*my_soil_box\)$/\1 42/' \
          -e 's/^\(#add_surface_roughness: .*my_soil_box\)$/\1 43/' > soil3d.in
}

make_inputs
for m in "${models[@]}"; do
  for prec in single double; do
    echo "== $m  CPU    $prec"
    python -m gprMax "$m.in" -cpu_precision "$prec" > "${m}_cpu_${prec}.log" 2>&1 \
      && mv "$m.h5" "${m}_cpu_${prec}.h5" || echo "   FAILED, see ${m}_cpu_${prec}.log"
    echo "== $m  OpenCL $prec"
    python -m gprMax "$m.in" -opencl -gpu_precision "$prec" > "${m}_opencl_${prec}.log" 2>&1 \
      && mv "$m.h5" "${m}_opencl_${prec}.h5" || echo "   FAILED, see ${m}_opencl_${prec}.log"
  done
done
python compare_backends.py "${models[@]}"
