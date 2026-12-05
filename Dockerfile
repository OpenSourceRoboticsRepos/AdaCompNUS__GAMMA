# GAMMA (RAL 2022) - geometric agent motion prediction, C++ library + predictor example.
# CPU only, no GPU, no network training. Bundled datasets (ETH/UCY/UTown/CROSS) are used.
#
# Build:   docker build --progress=plain -t osrr/adacompnus__gamma:demo .
#
# Run the demo (predict on all 8 bundled datasets, compute ADE/FDE with gamma_compute_accuracy.py):
#          docker run --rm --name osrr_gamma osrr/adacompnus__gamma:demo
#          docker run --rm --name osrr_gamma osrr/adacompnus__gamma:demo /opt/GAMMA/docker/run_demo.sh Eth Hotel
#
# Dataset names: Eth Hotel Zara01 Zara02 Univ001 Univ003 Utown Cross_ct
# The dataset is a compile-time constant in examples/prediction/AgentInfo.cpp, so the image
# builds one predictor per dataset (copy of the source with that line patched by sed;
# upstream files are not modified). Each lives in /work/<Dataset>/build/predictor and is
# run from that build dir (it reads ../dataset/ and writes ../gamma_output.txt).

FROM ubuntu:20.04

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential cmake python3 python3-numpy \
    && rm -rf /var/lib/apt/lists/*

COPY . /opt/GAMMA
RUN bash /opt/GAMMA/docker/build_all.sh

CMD ["/opt/GAMMA/docker/run_demo.sh"]
