# Crowd panic detection — YOLO + OpenCV optical flow
FROM python:3.12-slim-bookworm

ENV PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

# OpenCV runtime libs + ffmpeg (video I/O) + aplay (alarm.py on Linux)
RUN apt-get update && apt-get install -y --no-install-recommends \
    ffmpeg \
    libgl1 \
    libglib2.0-0 \
    libgomp1 \
    libsm6 \
    libxext6 \
    libxrender1 \
    alsa-utils \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# CPU-only PyTorch keeps the image smaller than the default CUDA wheel
RUN pip install --no-cache-dir \
    torch torchvision \
    --index-url https://download.pytorch.org/whl/cpu

COPY Panic_detector_CCTV/test_3/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY Panic_detector_CCTV/test_3/ .

# real.py opens a GUI window (cv2.imshow). For local display, forward X11:
#   docker run --rm -e DISPLAY -v /tmp/.X11-unix:/tmp/.X11-unix ...
# For headless servers, run with a host that has a display or adapt real.py to write output video.
ENTRYPOINT ["python", "real.py"]
