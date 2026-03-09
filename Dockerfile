# Stage 1: Builder
# Install Python dependencies into an isolated /deps directory.
# This keeps the final image clean (no pip cache, no build tools).
FROM --platform=linux/amd64 python:3.12-slim AS builder

WORKDIR /build
COPY requirements.txt .
# --target installs packages into /deps instead of system site-packages,
# so we can copy just the deps to the final image without pip itself.
RUN pip install --no-cache-dir --target=/deps -r requirements.txt

# Stage 2: Runtime
# Pinned to linux/amd64 because ECS Fargate only runs amd64 containers.
# Without this, building on Apple Silicon (arm64) produces an incompatible image.
FROM --platform=linux/amd64 python:3.12-slim

# Create a non-root user to run the app (security best practice).
RUN addgroup --system app && adduser --system --ingroup app app
WORKDIR /app

# Copy installed dependencies from the builder stage.
COPY --from=builder /deps /deps
COPY main.py .

# PYTHONPATH: tells Python where to find the installed packages.
# PATH: includes /deps/bin so executables like uvicorn are found.
# PYTHONUNBUFFERED: ensures logs are flushed immediately (important for CloudWatch).
ENV PYTHONPATH=/deps \
    PATH="/deps/bin:$PATH" \
    PYTHONUNBUFFERED=1 \
    PORT=8080

EXPOSE 8080

# Run as the non-root "app" user instead of root.
USER app

# Start the ASGI server. Port must match the ECS task definition and health checks.
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8080"]
