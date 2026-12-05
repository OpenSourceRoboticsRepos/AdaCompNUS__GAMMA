#!/bin/bash
# Build one GAMMA predictor per dataset under /work/<Dataset>/ (sed-patched copies of the source).
set -e
SRC=/opt/GAMMA
DATASETS="Eth Hotel Zara01 Zara02 Univ001 Univ003 Utown Cross_ct"
for ds in $DATASETS; do
  W=/work/$ds
  mkdir -p $W
  cp -r $SRC/CMakeLists.txt $SRC/src $SRC/examples $W/
  ln -s $SRC/dataset $W/dataset
  cp $SRC/gamma_compute_accuracy.py $W/
  sed -i "s/const DatasetNs::Dataset dataset = DatasetNs::[A-Za-z0-9_]*;/const DatasetNs::Dataset dataset = DatasetNs::$ds;/" \
      $W/examples/prediction/AgentInfo.cpp
  grep -q "DatasetNs::$ds;" $W/examples/prediction/AgentInfo.cpp
  mkdir -p $W/build && cd $W/build
  cmake -DCMAKE_BUILD_TYPE=Release .. > /dev/null
  make -j"$(nproc)" 2>&1 | grep -E "error|Built target" || true
  test -x $W/build/examples/predictor
done
echo "[build] all predictors built"
