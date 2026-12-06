# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

GAMMA (General Agent Motion Model for Autonomous driving, RAL 2022, arXiv 1906.01566) is an
analytical (no training) motion-prediction model for heterogeneous traffic agents. Each agent's motion
is a constrained optimisation in velocity space (RVO/ORCA-style linear programs with polygonal agent
geometry, kinematic constraints and road context), combined with Bayesian inference over behavioural
states (intended route/goal, attention). Pure C++11, no external dependencies.

## Architecture

```
CMakeLists.txt          top level (add_subdirectory src, examples)
src/                    library GAMMA (static): RVOSimulator, Agent (velocity-space LP), KdTree,
                        Obstacle, ConvexHull/Minkowski (polygons), GammaParams/AgentParams
examples/prediction/    executable `predictor`
  AgentInfo.cpp         GlobalParams: dataset selection (compile-time const!), horizon, radii ...
  Predict.cpp           GammaPredictor: LoadData (../dataset/<name>/frame_*_agent_*.txt),
                        obstacles/directions (CROSS only), runs prediction, writes ../gamma_output.txt
  WorldBelief.cpp       goal/intention belief update
  LearnBounds.cpp       agent bounding polygons
dataset/                ETH (eth, hotel), UCY (zara1, zara2, univ/students001|003), UTown, Cross_ct
gamma_compute_accuracy.py  reads ./gamma_output.txt, prints #trajectories, ADE, FDE (12 frames = 4.8 s)
```

Paths are relative: run `predictor` from `build/` (reads `../dataset/`, writes `../gamma_output.txt`)
and the accuracy script from the repo root.

## Build / run

```bash
mkdir -p build && cd build && cmake .. && make
./examples/predictor            # ETH by default
cd .. && python3 gamma_compute_accuracy.py
```

To change dataset edit `const DatasetNs::Dataset dataset = DatasetNs::Eth;` in
`examples/prediction/AgentInfo.cpp` (Eth Hotel Zara01 Zara02 Univ001 Univ003 Utown Cross_ct) and rebuild.

## Docker

`Dockerfile` (replication addition, Ubuntu 20.04, CPU only) builds one predictor per dataset via
`docker/build_all.sh` (sed-patched copies in `/work/<Dataset>/`, upstream untouched). Default command
`docker/run_demo.sh [datasets...]` runs prediction + accuracy on every bundled dataset, prints a table
compared with the paper's Table I/II and `[demo] RESULT: PASS|FAIL` (~1 min total).

```bash
docker build --progress=plain -t osrr/adacompnus__gamma:demo .
docker run --rm --name osrr_gamma osrr/adacompnus__gamma:demo
docker run --rm --name osrr_gamma osrr/adacompnus__gamma:demo /opt/GAMMA/docker/run_demo.sh Eth Cross_ct
```

<!-- osrr-prebuilt-image -->
- Prebuilt image (instead of building): the fork's GitHub Actions workflow (`.github/workflows/osrr-docker.yml`)
  builds this Dockerfile on every push to `osrr-replication` and publishes it as a public package (linux/amd64):
  `docker pull ghcr.io/opensourceroboticsrepos/adacompnus__gamma:demo`
  `docker tag ghcr.io/opensourceroboticsrepos/adacompnus__gamma:demo osrr/adacompnus__gamma:demo`
  then use the same `docker run` command as above. The demo itself still runs locally (data/GPU as noted above).
