FROM ubuntu:24.04

# Install Blender 4.x from official PPA for latest version
RUN apt-get update && apt-get install -y \
    software-properties-common \
    && add-apt-repository ppa:savoury1/blender \
    && apt-get update && apt-get install -y \
    blender \
    python3 \
    python3-pip \
    xvfb \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace
COPY scripts/blender/ /workspace/scripts/

# Run Blender in headless mode
ENTRYPOINT ["blender", "--background", "--python"]
