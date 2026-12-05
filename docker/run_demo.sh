#!/bin/bash
# Run GAMMA prediction + accuracy (ADE/FDE over 4.8 s horizon, metres) on bundled datasets.
DATASETS=${*:-"Eth Hotel Zara01 Zara02 Univ001 Univ003 Utown Cross_ct"}
fail=0
printf "%-10s %8s %8s %8s %6s\n" dataset trajs ADE FDE sec > /tmp/summary.txt
for ds in $DATASETS; do
  W=/work/$ds
  if [ ! -x $W/build/examples/predictor ]; then echo "[demo] unknown dataset $ds"; fail=1; continue; fi
  echo "[demo] === $ds: running GAMMA predictor ==="
  rm -f $W/gamma_output.txt
  t0=$(date +%s)
  (cd $W/build && ./examples/predictor > $W/predictor.log 2>&1)
  rc=$?
  t1=$(date +%s)
  lines=$(wc -l < $W/gamma_output.txt 2>/dev/null || echo 0)
  echo "[demo] $ds predictor exit=$rc, gamma_output.txt lines=$lines, $((t1-t0)) s"
  if [ $rc -ne 0 ] || [ "$lines" -eq 0 ]; then tail -5 $W/predictor.log; fail=1; continue; fi
  out=$(cd $W && python3 gamma_compute_accuracy.py 2>&1)
  echo "$out"
  n=$(echo "$out" | awk -F': ' '/total number of trajectories/{print $2}' | tr -d ' ')
  ade=$(echo "$out" | awk -F': ' '/^ade/{print $2}' | tr -d ' ')
  fde=$(echo "$out" | awk -F': ' '/^fde/{print $2}' | tr -d ' ')
  if [ -z "$ade" ] || [ "$ade" = "nan" ]; then fail=1; fi
  printf "%-10s %8s %8.3f %8.3f %6s\n" "$ds" "$n" "$ade" "$fde" "$((t1-t0))" >> /tmp/summary.txt
done
echo "[demo] ===== summary (ADE/FDE in metres, 12 frames = 4.8 s) ====="
# Paper (RAL 2022, Table I deterministic GAMMA / Table II) reference values.
python3 - /tmp/summary.txt <<'PY'
import sys
paper = {"Eth":(0.51,1.08),"Hotel":(0.28,0.59),"Zara01":(0.36,0.86),"Zara02":(0.28,0.68),
         "Univ":(0.44,1.06),"Utown":(0.32,0.84),"Cross_ct":(0.64,1.77)}
rows = {}
for l in open(sys.argv[1]).read().splitlines()[1:]:
    d,n,a,f,t = l.split(); rows[d]=(float(n),float(a),float(f))
if "Univ001" in rows and "Univ003" in rows:   # paper reports UNIV = students001+003 pooled
    n1,a1,f1 = rows["Univ001"]; n3,a3,f3 = rows["Univ003"]
    rows["Univ"] = (n1+n3,(n1*a1+n3*a3)/(n1+n3),(n1*f1+n3*f3)/(n1+n3))
print("%-10s %8s %14s %14s" % ("dataset","trajs","ours ADE/FDE","paper ADE/FDE"))
for d,(n,a,f) in rows.items():
    p = paper.get(d)
    print("%-10s %8d %6.3f/%-7.3f %s" % (d,n,a,f,"%.2f/%.2f"%p if p else "-"))
PY
if [ $fail -eq 0 ]; then echo "[demo] RESULT: PASS"; else echo "[demo] RESULT: FAIL"; exit 1; fi
