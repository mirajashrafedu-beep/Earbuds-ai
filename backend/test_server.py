"""
Simple test server to verify FastAPI is working
"""
from fastapi import FastAPI
import uvicorn

app = FastAPI(title="Test API")

@app.get("/")
def read_root():
    return {"message": "Server is working!", "status": "ok"}

@app.get("/test")
def test():
    return {"test": "success"}

if __name__ == "__main__":
    print("=" * 50)
    print("Starting test server...")
    print("Open: http://localhost:8000")
    print("Docs: http://localhost:8000/docs")
    print("=" * 50)
    uvicorn.run(app, host="0.0.0.0", port=8000)
