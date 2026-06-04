# AWS Deployment Guide

This document explains how to deploy the `backend` FastAPI service to AWS using Docker, ECR, and ECS Fargate.

## Overview

The backend is containerized by `backend/Dockerfile` and exposes the FastAPI app on port `8000`.

The recommended AWS deployment path is:
1. Build the Docker image locally.
2. Push the image to Amazon ECR.
3. Create an ECS Fargate task definition and service.
4. Use an Application Load Balancer (ALB) for HTTP and WebSocket traffic.
5. Store environment variables securely in AWS Secrets Manager or ECS task definitions.

## Prerequisites

- AWS CLI configured with your AWS account credentials
- Docker installed and running
- AWS account with permissions for ECR, ECS, IAM, ALB, and CloudWatch
- `backend` dependencies installed locally for testing (optional)

## Build and test locally

```powershell
cd c:\Earbude_ai\backend
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Open http://localhost:8000/docs to confirm the API is running.

## Build Docker image

```powershell
docker build -t translation-earbuds-api:latest .
```

## Push to Amazon ECR

1. Create an ECR repository:

```powershell
aws ecr create-repository --repository-name translation-earbuds-api --region us-east-1
```

2. Authenticate Docker to ECR:

```powershell
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin <AWS_ACCOUNT_ID>.dkr.ecr.us-east-1.amazonaws.com
```

3. Tag and push the image:

```powershell
docker tag translation-earbuds-api:latest <AWS_ACCOUNT_ID>.dkr.ecr.us-east-1.amazonaws.com/translation-earbuds-api:latest
docker push <AWS_ACCOUNT_ID>.dkr.ecr.us-east-1.amazonaws.com/translation-earbuds-api:latest
```

## ECS Fargate deployment

### Task definition

Create an ECS task definition for Fargate using the ECR image and these container settings:
- container port: `8000`
- command: `uvicorn app.main:app --host 0.0.0.0 --port 8000 --workers 4 --proxy-headers`
- CPU: `512` or `1024`
- Memory: `1024` or `2048`
- Environment variables:
  - `OPENAI_API_KEY`
  - `GOOGLE_TRANSLATE_API_KEY`
  - `ELEVENLABS_API_KEY`
  - `SECRET_KEY`
  - `DATABASE_URL` (optional)
  - `REDIS_URL` (optional)
  - `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` (optional, only if using AWS services directly)
  - `WHISPER_MODEL`
  - `WHISPER_DEVICE`

### Service and cluster

1. Create an ECS cluster in your chosen region.
2. Create an ECS service using Fargate.
3. Attach the service to an Application Load Balancer.
4. Configure the target group health check for `http://<target-ip>:8000/api/health`.

## ALB and WebSocket support

Use an Application Load Balancer with the following settings:
- Protocol: HTTPS (or HTTP for internal use)
- Listener port: `443`
- Forward to target group on port `8000`
- Enable HTTP/1.1 and WebSocket support
- Set `Idle timeout` to `60` or higher for WebSocket sessions

WebSocket endpoint:
- `wss://<your-domain>/api/ws/translate`

## Environment and secrets

Store sensitive values securely:
- AWS Secrets Manager
- Parameter Store
- ECS task definition secrets

Example values:
- `SECRET_KEY`
- `OPENAI_API_KEY`
- `GOOGLE_TRANSLATE_API_KEY`
- `ELEVENLABS_API_KEY`
- `DATABASE_URL`
- `REDIS_URL`

## Production best practices

- Do not use `--reload` in production
- Use `uvicorn app.main:app --host 0.0.0.0 --port 8000 --workers 4 --proxy-headers`
- Use `WHISPER_DEVICE=cuda` only with GPU-backed instances
- Scale Fargate tasks based on CPU and memory utilization
- Use CloudWatch logs for request/error monitoring
- Add security headers via ALB or a reverse proxy

## Local development with Docker Compose

Use `backend/docker-compose.yml` for local testing of the backend, PostgreSQL, and Redis services.

```powershell
cd c:\Earbude_ai\backend
docker compose up --build
```

## Troubleshooting

- If the API fails to start, make sure the `backend` package import path is correct by running `python -m app.main`
- Confirm `ffmpeg` is installed in the container image (Dockerfile already installs it)
- Check AWS CloudWatch logs for health check and runtime errors
- If WebSocket connections fail, verify the ALB idle timeout and protocol settings
