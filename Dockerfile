FROM ubuntu:24.04


RUN apt-get update && apt-get install -y \
    build-essential \
    git \
    cmake \
    autoconf \
    automake \
    libtool \
    device-tree-compiler \
    libboost-regex-dev \
    libboost-system-dev \
    ca-certificates \
    wget

#RISC-V cross-compiler
RUN apt-get install -y \
    gcc-riscv64-unknown-elf \
    binutils-riscv64-unknown-elf

#pike ISS
RUN git clone --branch v1.1.0 --depth 1 \
    https://github.com/riscv-software-src/riscv-isa-sim.git \
    /opt/spike

RUN sed -i '1i #include <stdint.h>' /opt/spike/fesvr/device.h

RUN cd /opt/spike && \
    mkdir build && \
    cd build && \
    ../configure --prefix=/usr/local && \
    make -j4 && \
    make install

#Newlib
RUN apt-get update && apt-get install -y \
    newlib-source \
    texinfo

RUN mkdir -p /opt/newlib /opt/newlib-build && \
    tar -xf /usr/src/newlib/newlib-4.4.0.20231231.tar.xz \
    -C /opt/newlib --strip-components=1 && \
    cd /opt/newlib-build && \
    /opt/newlib/configure \
    --target=riscv64-unknown-elf \
    --prefix=/usr \
    --disable-multilib && \
    make -j4 && \
    make install

RUN mkdir -p /usr/lib/riscv64-unknown-elf && \
    ln -s /usr/riscv64-unknown-elf/lib \
    /usr/lib/riscv64-unknown-elf/lib && \
    ln -s /usr/riscv64-unknown-elf/include \
    /usr/lib/riscv64-unknown-elf/include

#Proxy Kernel
RUN git clone --branch v1.0.0 --depth 1 \
    https://github.com/riscv-software-src/riscv-pk.git \
    /opt/riscv-pk

RUN cd /opt/riscv-pk && \
    mkdir build && \
    cd build && \
    ../configure --prefix=/usr/local \
    --host=riscv64-unknown-elf && \
    make -j4 \
    march=-march=rv64imafdc_zicsr_zifencei \
    mabi=-mabi=lp64d && \
    make install \
    march=-march=rv64imafdc_zicsr_zifencei \
    mabi=-mabi=lp64d

WORKDIR /assignment
RUN apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y \
    python3 \
    python3-numpy \
    python3-matplotlib

RUN git clone --depth 1 --branch 2.3.3 \
    https://github.com/accellera-official/systemc.git \
    /opt/systemc

RUN cmake -S /opt/systemc -B /opt/systemc/build \
    -DCMAKE_INSTALL_PREFIX=/usr/local/systemc \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_CXX_STANDARD=17 && \
    cmake --build /opt/systemc/build -j4 && \
    cmake --install /opt/systemc/build

COPY patches/spike-systemc.patch /tmp/spike-systemc.patch

RUN cd /opt/spike && \
    git apply /tmp/spike-systemc.patch && \
    cd build && \
    make -j4 libriscv.a

WORKDIR /assignment
