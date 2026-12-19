#!/bin/bash
# Round 2 of invalid-input experiments. Each case = base model + ONE change.
mkdir -p ~/projects/experiments/round2 && cd ~/projects/experiments/round2 || exit 1
rm -f case_*.in case_*.out summary.txt

base() {
cat <<'B'
#title: Round 2 base model
#domain: 0.5 0.5 inf
#dx_dy_dz: 0.005 0.005 0.005
#time_window: 3e-9
#material: 7 0.001 1 0 limestone
#waveform: ricker 1 1e9 my_pulse
#hertzian_dipole: z 0.20 0.40 inf my_pulse
#rx: 0.30 0.40 inf
#box: 0 0 0 0.5 0.35 inf limestone
B
}

make() { base | sed "$2" > "case_$1.in"; }

make 00_control             's/^XX//'
make 01_neg_conductivity    's/^#material: .*/#material: 7 -0.001 1 0 limestone/'
make 02_zero_mu_r           's/^#material: .*/#material: 7 0.001 0 0 limestone/'
make 03_freq_zero           's/^#waveform: .*/#waveform: ricker 1 0 my_pulse/'
make 04_freq_negative       's/^#waveform: .*/#waveform: ricker 1 -1e9 my_pulse/'
make 05_amp_zero            's/^#waveform: .*/#waveform: ricker 0 1e9 my_pulse/'
make 06_window_tiny         's/^#time_window: .*/#time_window: 1e-15/'
make 07_window_zero         's/^#time_window: .*/#time_window: 0/'
make 08_dipole_in_pml       's/^#hertzian_dipole: .*/#hertzian_dipole: z 0.01 0.40 inf my_pulse/'
make 09_rx_bad_output       's/^#rx: .*/#rx: 0.30 0.40 inf myrx Ez Qq/'
make 10_cyl_radius_zero     's/^#box: .*/#box: 0 0 0 0.5 0.35 inf limestone\n#cylinder: 0.25 0.2 0 0.25 0.2 inf 0 free_space/'
make 11_duplicate_material  's/^#material: .*/#material: 7 0.001 1 0 limestone\n#material: 9 0.01 1 0 limestone/'
make 12_unknown_waveform    's/^#waveform: .*/#waveform: notawave 1 1e9 my_pulse/'
make 13_undefined_material  '/^#box/ s/ limestone$/ granite/'
make 14_soil_fractions      's/^#box: .*/#soil_peplinski: 0.8 0.5 2.0 2.66 0.001 0.25 mysoil\n#fractal_box: 0 0 0 0.5 0.35 inf 1.5 1 1 1 50 mysoil mybox/'

for f in case_*.in; do
  timeout 300 python -m gprMax "$f" > "${f%.in}.out" 2>&1
  code=$?
  last=$(grep -E "Error|error|Warning|warning|Exception" "${f%.in}.out" | tail -n 1 | cut -c1-200)
  printf "%-28s exit=%-3s %s\n" "${f%.in}" "$code" "${last:-<no error or warning>}" | tee -a summary.txt
done
echo; echo "Full outputs: ~/projects/experiments/round2/case_*.out"
