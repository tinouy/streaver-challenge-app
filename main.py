from fastapi import FastAPI, Response

app = FastAPI(title="Streaver Challenge", docs_url=None, redoc_url=None)


@app.get("/")
async def root():
    return {"status": "ok", "message": "Hello, Streaver!"}


@app.get("/health")
async def health():
    return {"status": "healthy", "message": "Service is running"}


@app.get("/error")
async def error():
    return Response(
        content='{"status":"error","message":"Internal Server Error"}',
        status_code=500,
        media_type="application/json",
    )
