# syntax=docker/dockerfile:1.4

# Use a base image that matches the project's environment.yml for reproducibility
FROM pytorch/pytorch:2.0.1-cuda11.8-cudnn8-devel
ENV CUDA_HOME=/usr/local/cuda-11.8

WORKDIR /app

# Copy the environment definition file first to leverage Docker layer caching
COPY environment.yml .

# Create the conda environment from the file.
# This installs all Python dependencies, including PyTorch, in a dedicated environment.
# Caching the conda packages directory can speed up subsequent builds.
RUN --mount=type=cache,target=/opt/conda/pkgs \
    conda env create -f environment.yml && \
    # Clean up conda cache to reduce image size
    conda clean -afy

# Copy the rest of the application code
COPY . .

# Activate the conda environment for all subsequent commands
SHELL ["conda", "run", "-n", "HITL_AAL_L", "/bin/bash", "-c"]

# Expose the Jupyter Notebook port
EXPOSE 8888

# Start the Jupyter Notebook server.
# The command runs inside the 'HITL_AAL_L' conda environment.
CMD ["jupyter", "notebook", "--ip=0.0.0.0", "--port=8888", "--no-browser", "--allow-root", "--NotebookApp.token=''", "--NotebookApp.password=''"]