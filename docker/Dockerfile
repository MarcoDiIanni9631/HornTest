# SmartHornTest: all the tools of the pipeline in one image.
# Versions are the ones used in the thesis (Chapter 5).
#
# Build:  docker build -t smarthorntest .
# Run:    docker run --rm -it -v "$PWD":/work smarthorntest

# ---------------------------------------------------------------
# 1. Base: the official SWI-Prolog image (thesis: 9.3.31, which has no amd64
#    image on Docker Hub, so the next patch release 9.3.32 is used)
# ---------------------------------------------------------------
ARG SWIPL_VERSION=9.3.32
FROM swipl:${SWIPL_VERSION}

# ---------------------------------------------------------------
# 2. System packages: compiler for the bridge, git, Python
# ---------------------------------------------------------------
RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential git curl unzip rsync ca-certificates \
        python3 python3-venv python3-dev \
    && rm -rf /var/lib/apt/lists/*

# ---------------------------------------------------------------
# 3. Python environment with the libraries the scripts use
#    (z3-solver gives both the Python API and the Z3 library for the bridge)
# ---------------------------------------------------------------
RUN python3 -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"
RUN pip install --no-cache-dir z3-solver==4.15.3.0 networkx numpy pandas

# ---------------------------------------------------------------
# 4. solc 0.8.29 (for the SolCMC route) and Foundry 1.0.0 (for the tests)
# ---------------------------------------------------------------
RUN curl -sL -o /usr/local/bin/solc \
        https://github.com/ethereum/solidity/releases/download/v0.8.29/solc-static-linux \
    && chmod +x /usr/local/bin/solc \
    && curl -sL https://github.com/foundry-rs/foundry/releases/download/v1.0.0/foundry_v1.0.0_linux_amd64.tar.gz \
        | tar -xz -C /usr/local/bin

# ---------------------------------------------------------------
# 5. SmartHornTest and its dependencies, with install.sh
#    (grey, yul-chc branch thesis, swi-prolog-z3 bridge, forge-std)
# ---------------------------------------------------------------
WORKDIR /opt/smt
# SMARTHORNTEST_REF: the commit to use (default: the one tested on 30/11/2026)
ARG SMARTHORNTEST_REF=c0deeae1
RUN git clone https://github.com/MarcoDiIanni9631/SmartHornTest.git smarthorntest \
    && git -C smarthorntest checkout -q "$SMARTHORNTEST_REF" \
    && bash smarthorntest/script/install.sh

# smt2map (SolCMC route: SMT-LIB CHCs -> Prolog clauses). It needs the
# VeriMAP transformer files, which are already public in yul-chc, plus two
# files that are not: src/smt2map.pl (VeriMAP, included with the permission
# of the authors) and src/smtlib2_parser.pl (HHU Duesseldorf, EPL 1.0).
COPY verimap_smt2map/ /tmp/verimap_smt2map/
RUN cp -r /opt/smt/yul-chc /opt/smt/verimap \
    && rm -rf /opt/smt/verimap/.git \
    && cp -r /tmp/verimap_smt2map/. /opt/smt/verimap/ \
    && chmod +x /opt/smt/verimap/scripts/smt2map \
    && rm -rf /tmp/verimap_smt2map

# the bridge needs the Z3 library at run time
ENV LD_LIBRARY_PATH="/opt/smt/z3/bin:/opt/smt/swi-prolog-z3"

# ---------------------------------------------------------------
# 6. ChcViz (CHC graph, Chapter 7): Graphviz, Logtalk 3.77 and CHCViz
# ---------------------------------------------------------------
RUN apt-get update && apt-get install -y --no-install-recommends graphviz \
    && rm -rf /var/lib/apt/lists/* \
    && curl -sL https://github.com/LogtalkDotOrg/logtalk3/archive/refs/tags/lgt3770stable.tar.gz | tar -xz -C /tmp \
    && cd /tmp/logtalk3-lgt3770stable/scripts && ./install.sh -p /usr/local \
    && cd / && rm -rf /tmp/logtalk3-lgt3770stable \
    && git clone --depth 1 https://github.com/MarcoDiIanni9631/CHCViz.git /opt/smt/CHCViz \
    && printf '#!/bin/sh\nexec python3 /opt/smt/CHCViz/chcviz.py "$@"\n' > /usr/local/bin/chcviz \
    && chmod +x /usr/local/bin/chcviz
# Slither, for the control-flow graph of the Solidity source (same version as on the server)
# slither brings solc-select, whose "solc" launcher would hide solc 0.8.29
# (it downloads the latest solc instead): remove it, slither uses solc 0.8.29
RUN pip install --no-cache-dir slither-analyzer==0.11.6 \
    && rm -f /opt/venv/bin/solc \
    && solc --version | grep -q 0.8.29
ENV LOGTALKHOME=/usr/local/share/logtalk
ENV LOGTALKUSER=/tmp/logtalk

# grey and yul-chc write their temporary files inside their own folders:
# make the tool folders writable, so the container can run as a normal user
RUN chmod -R a+rwX /opt/smt

# ---------------------------------------------------------------
# 7. Working folder: the user's contracts are mounted here
# ---------------------------------------------------------------
WORKDIR /work
CMD ["bash"]
