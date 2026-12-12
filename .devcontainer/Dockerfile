# Codespace image: Ubuntu + OSS CAD Suite (Yosys, Icarus, Verilator, cocotb, GTKWave, Surfer).
FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

# Pin one OSS CAD Suite release for the whole semester (tags are dates).
ARG OSS_CAD_DATE=2026-12-06

# make, a C++ compiler and the lz4/zlib headers are needed for Verilator simulation with FST waveforms.
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends build-essential liblz4-dev zlib1g-dev \
 && rm -rf /var/lib/apt/lists/*

RUN D="$(echo "${OSS_CAD_DATE}" | tr -d -)" \
 && curl -fsSL "https://github.com/YosysHQ/oss-cad-suite-build/releases/download/${OSS_CAD_DATE}/oss-cad-suite-linux-x64-${D}.tgz" \
    | tar -xz -C /opt

# Same variables the suite's own "environment" script sets.
ENV VIRTUAL_ENV=/opt/oss-cad-suite \
    VERILATOR_ROOT=/opt/oss-cad-suite/share/verilator \
    GHDL_PREFIX=/opt/oss-cad-suite/lib/ghdl \
    PATH=/opt/oss-cad-suite/bin:/opt/oss-cad-suite/py3bin:${PATH}
