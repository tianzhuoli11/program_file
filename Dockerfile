# 带开发组件（devel）的镜像才有 nvcc；runtime 镜像没有 nvcc
FROM nvidia/cuda:11.8.0-devel-ubuntu20.04

# 让 apt 静默、不交互
ENV DEBIAN_FRONTEND=noninteractive
# Conda 安装目录
ENV CONDA_DIR=/opt/conda
ENV PATH=$CONDA_DIR/bin:$PATH
# 让某些深度学习库在容器里默认开启 CUDA
ENV FORCE_CUDA=1

# 1) 基础工具 & 证书 & 编译依赖
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl wget git nano vim \
    build-essential cmake pkg-config \
    libglib2.0-0 libsm6 libxext6 libxrender1 \
    sudo tzdata && \
    rm -rf /var/lib/apt/lists/*

# 2) 安装 Mambaforge（Conda 发行版，内置 mamba，速度快、包干净）
#    也可以换成 Miniconda，只需改下载链接
ARG MAMBAFORGE_VERSION=24.3.0-0
RUN wget -q https://github.com/conda-forge/miniforge/releases/download/$MAMBAFORGE_VERSION/Mambaforge-$MAMBAFORGE_VERSION-Linux-x86_64.sh -O /tmp/mambaforge.sh && \
    bash /tmp/mambaforge.sh -b -p $CONDA_DIR && \
    rm -f /tmp/mambaforge.sh

# 3) 配置 conda/mamba 默认通道，装常用工具
SHELL ["/bin/bash", "-lc"]
RUN conda config --system --set always_yes true && \
    conda config --system --add channels conda-forge && \
    conda config --system --set channel_priority strict && \
    conda install python=3.10 pip mamba && \
    conda clean -afy

# 4) 创建非 root 用户（可选但推荐）
ARG USERNAME=appuser
ARG USER_UID=1000
ARG USER_GID=1000
RUN groupadd --gid ${USER_GID} ${USERNAME} && \
    useradd -m -s /bin/bash --uid ${USER_UID} --gid ${USER_GID} ${USERNAME} && \
    usermod -aG sudo ${USERNAME} && \
    echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/90-${USERNAME}

# 5) 工作目录
WORKDIR /workspace
RUN chown -R ${USERNAME}:${USERNAME} /workspace

# 6)（可选）在构建时打印 nvcc 版本，确保镜像带 nvcc
RUN nvcc -V

# 切换到普通用户
USER ${USERNAME}

# 7) 初始化 conda 到 bash（打开终端就有 conda 环境）
RUN conda init bash

# 进入容器默认就是 bash
ENTRYPOINT ["/bin/bash"]
