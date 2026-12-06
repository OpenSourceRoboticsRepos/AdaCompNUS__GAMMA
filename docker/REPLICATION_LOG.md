---
venue: RAL
year: 2022
repo: AdaCompNUS__GAMMA
url: https://github.com/AdaCompNUS/GAMMA
commit: c797096
paper: "GAMMA: A General Agent Motion Model for Autonomous Driving"
languages: C++, Python
ros: none
upstream_docker: none
replication_files: CLAUDE.md, Dockerfile, .dockerignore, docker/build_all.sh, docker/run_demo.sh
base_image: ubuntu:20.04
gpu_required: "no"
data: bundled
demo: GAMMA prediction (12 frames / 4.8 s) on all 8 bundled datasets (ETH, Hotel, Zara1/2, Univ001/003, UTown, CROSS) + gamma_compute_accuracy.py ADE/FDE, compared with paper Tables I/II
run_command: docker build --progress=plain -t osrr/adacompnus__gamma:demo . && docker run --rm --name osrr_gamma osrr/adacompnus__gamma:demo
result: success
result_detail: "ADE/FDE (m) ETH 0.507/1.085, Hotel 0.284/0.593, Zara1 0.358/0.858, Zara2 0.282/0.683, Univ 0.443/1.065, UTown 0.343/0.841, CROSS 0.654/1.793 vs paper 0.51/1.08, 0.28/0.59, 0.36/0.86, 0.28/0.68, 0.44/1.06, 0.32/0.84, 0.64/1.77; RESULT: PASS"
fixes: none needed in code; dataset is a compile-time constant so the image builds 8 sed-patched copies of the predictor (upstream files untouched)
image_size: 474 MB
build_minutes: 1
work_minutes: 20
date: "2026-12-05"
---

## Summary

GAMMA is an analytical (training-free) C++ motion-prediction model. It builds cleanly with Ubuntu 20.04's
gcc 9/cmake, with no code changes. The Docker demo runs the paper's own evaluation pipeline (the `predictor`
example and then `gamma_compute_accuracy.py`) on every bundled dataset in about one minute on CPU. The deterministic
ADE/FDE values reproduce the paper's Table I (ETH/UCY) to two decimals and Table II (UTOWN/CROSS) to within 0.02 m.

## Repository

- `src/`: GAMMA library (RVO2-derived simulator with polygonal agents, kinematic constraints, velocity-space LP).
- `examples/prediction/`: `predictor` executable. The dataset is selected by a compile-time `const` in `AgentInfo.cpp`. It reads `../dataset/...` and writes `../gamma_output.txt`.
- `dataset/`: ETH (eth, hotel), UCY (zara1, zara2, univ/students001, students003), UTown, Cross_ct (with obstacles/directions). Total size is small and bundled.
- `gamma_compute_accuracy.py`: ADE/FDE over 12 frames (4.8 s, 0.4 s/frame).
- No Dockerfile, no ROS, no GPU, no deep learning.

## Steps

1. Read the README, CMake files, `Predict.cpp`/`AgentInfo.cpp` and the accuracy script. The relative paths require running from `build/` with `dataset/` one level up. Switching datasets requires editing the source and recompiling.
2. Wrote `Dockerfile` (ubuntu:20.04 + build-essential, cmake, python3-numpy). `docker/build_all.sh` copies `CMakeLists.txt`, `src` and `examples` into `/work/<Dataset>/` for each of the 8 datasets, symlinks `dataset`, sed-patches the dataset constant, and builds (Release). The build took about 21 s and succeeded on the first try. There were only harmless warnings.
3. `docker/run_demo.sh` runs each predictor and the accuracy script, then prints a summary table. The first run already gave numbers equal to the paper.
4. Got the paper PDF (arXiv 1906.01566, RAL accepted version) and pulled out Table I/II. Added the paper reference values and a pooled Univ (students001+003, trajectory-weighted) row to the summary. Rebuilt and re-ran.

## Result

```
[demo] ===== summary (ADE/FDE in metres, 12 frames = 4.8 s) =====
dataset       trajs   ours ADE/FDE  paper ADE/FDE
Eth            3473  0.507/1.085   0.51/1.08
Hotel          1690  0.284/0.593   0.28/0.59
Zara01         2755  0.358/0.858   0.36/0.86
Zara02         6481  0.282/0.683   0.28/0.68
Univ001       14031  0.387/0.936   -
Univ003       11194  0.513/1.226   -
Utown           209  0.343/0.841   0.32/0.84
Cross_ct        972  0.654/1.793   0.64/1.77
Univ          25225  0.443/1.065   0.44/1.06
[demo] RESULT: PASS
```

Per-dataset predictor runtimes: Eth 7 s, Hotel 7 s, Zara01 2 s, Zara02 4 s, Univ001 25 s, Univ003 16 s, Utown <1 s, Cross_ct 1 s.

## How to reproduce

```bash
git clone -b osrr-replication https://github.com/OpenSourceRoboticsRepos/AdaCompNUS__GAMMA.git
cd AdaCompNUS__GAMMA
docker build --progress=plain -t osrr/adacompnus__gamma:demo .
docker run --rm --name osrr_gamma osrr/adacompnus__gamma:demo                     # all datasets
docker run --rm --name osrr_gamma osrr/adacompnus__gamma:demo /opt/GAMMA/docker/run_demo.sh Eth Cross_ct
```

## Limitations / notes

- CPU only. No GPU is used or needed. CARLA was not used: the paper's CARLA/SUMMIT simulation integration is not in this repo.
- Only the deterministic GAMMA was evaluated. The distributional GAMMA-d (best-of-20) numbers in Table I have no switch in the released code.
- UTown ADE is 0.343 vs the paper's 0.32 (FDE matches). CROSS is 0.654/1.793 vs 0.64/1.77. These are small deviations, probably from code changes after publication or float/compiler differences.
- The paper's runtime comparison (Table IV) was not reproduced.
- Build/run logs: /data/ecervera/replication_scratch/AdaCompNUS__GAMMA/{build.log,build2.log,run.log}.
