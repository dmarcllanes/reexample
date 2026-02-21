# -- Builder Stage --
FROM python:3.11-slim AS builder

WORKDIR /app

# Install uv for fast dependency resolution
RUN pip install uv

# Copy only the dependency requirements first
COPY pyproject.toml uv.lock ./

# Create virtual environment and install dependencies
# --no-install-project is used to avoid needing the application source code yet
RUN uv venv .venv && \
    uv sync --frozen --no-install-project --no-dev

# -- Final Stage --
FROM python:3.11-slim

WORKDIR /app

# Copy the virtual environment from the builder stage
COPY --from=builder /app/.venv /app/.venv

# Update PATH to use the virtual environment's binaries
ENV PATH="/app/.venv/bin:$PATH"

# Copy the rest of the application code
COPY . .

# FastHTML runs on port 5001 by default
EXPOSE 5001

# Command to run the application using the python executable from the virtual environment
CMD ["python", "main.py"]
