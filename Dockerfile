FROM python:3.12-slim-bookworm

ENV PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
        git ffmpeg libgl1 libglib2.0-0 libegl1 libgles2 llvm \
        libspatialindex-dev curl ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /opt
RUN git clone --depth 1 https://github.com/google/GNM.git gnm

WORKDIR /opt/gnm
# CPU-only torch first, so pip does not pull multi-GB CUDA wheels
RUN pip install --upgrade pip \
    && pip install torch --index-url https://download.pytorch.org/whl/cpu \
    && pip install -e ".[all]"

# smoke check: package imports
RUN python -c "import gnm; print('gnm ok')"

WORKDIR /workspace
CMD ["python", "-c", "import gnm; print('GNM ready')"]
