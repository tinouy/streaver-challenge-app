FROM --platform=linux/amd64 python:3.12-slim AS builder

WORKDIR /build
COPY requirements.txt .
RUN pip install --no-cache-dir --target=/deps -r requirements.txt

FROM --platform=linux/amd64 python:3.12-slim

RUN addgroup --system app && adduser --system --ingroup app app
WORKDIR /app

COPY --from=builder /deps /deps
COPY main.py .

ENV PYTHONPATH=/deps \
    PATH="/deps/bin:$PATH" \
    PYTHONUNBUFFERED=1 \
    PORT=8080

EXPOSE 8080


USER app
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8080"]
