from fastapi import FastAPI, Response

# Disable docs endpoints (/docs, /redoc) since this is a minimal API
# and we don't want to expose internal details publicly.
app = FastAPI(title="Streaver Challenge", docs_url=None, redoc_url=None)


@app.get("/")
async def root():
    """Main endpoint — returns a simple hello world response."""
    return {"status": "ok", "message": "Hello, Streaver!"}


@app.get("/health")
async def health():
    """Health check endpoint — used by the ALB target group and ECS container
    health checks to determine if the service is alive and ready for traffic."""
    return {"status": "healthy", "message": "Service is running"}


@app.get("/error")
async def error():
    """Intentional 500 error endpoint — used to validate that CloudWatch alarms
    and SNS alerting trigger correctly when the service returns 5XX responses."""
    return Response(
        content='{"status":"error","message":"Internal Server Error"}',
        status_code=500,
        media_type="application/json",
    )
