# Cloud Deployment Plan

## Overview

This document outlines the complete deployment strategy for the AI Translation Earbuds ecosystem, including infrastructure setup, CI/CD pipelines, monitoring, and scaling strategies.

## Infrastructure Architecture

### Cloud Provider: AWS (Primary)

**Reasons for AWS:**
- Global presence (25+ regions)
- Comprehensive AI/ML services
- Excellent scalability
- Strong security features
- Cost-effective for startups

**Alternative:** Google Cloud Platform (for AI services)

### Architecture Diagram

```
                        ┌─────────────────┐
                        │   Route 53      │
                        │   (DNS)         │
                        └────────┬────────┘
                                 │
                        ┌────────▼────────┐
                        │  CloudFront     │
                        │  (CDN)          │
                        └────────┬────────┘
                                 │
                ┌────────────────┼────────────────┐
                │                │                │
        ┌───────▼──────┐  ┌─────▼─────┐  ┌──────▼──────┐
        │   ALB (US)   │  │ ALB (EU)  │  │ ALB (Asia)  │
        │ Load Balancer│  │   Load    │  │    Load     │
        └───────┬──────┘  │  Balancer │  │  Balancer   │
                │         └─────┬─────┘  └──────┬──────┘
                │               │                │
        ┌───────▼──────────────▼────────────────▼──────┐
        │         ECS Fargate Clusters                  │
        │  ┌──────────┐  ┌──────────┐  ┌──────────┐   │
        │  │ FastAPI  │  │ FastAPI  │  │ FastAPI  │   │
        │  │Container │  │Container │  │Container │   │
        │  └──────────┘  └──────────┘  └──────────┘   │
        └───────────────────┬───────────────────────────┘
                            │
        ┌───────────────────┼───────────────────────────┐
        │                   │                           │
┌───────▼────────┐  ┌───────▼────────┐  ┌──────▼──────────┐
│  RDS PostgreSQL│  │ ElastiCache    │  │   S3 Bucket     │
│  (Multi-AZ)    │  │ Redis Cluster  │  │ Audio Files     │
│                │  │                │  │ + CloudFront    │
└────────────────┘  └────────────────┘  └─────────────────┘
        │
┌───────▼────────────────────────────────────────────────┐
│              AI Processing Layer                        │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐ │
│  │   Lambda     │  │  SageMaker   │  │     SQS      │ │
│  │  Functions   │  │  Endpoints   │  │    Queue     │ │
│  └──────────────┘  └──────────────┘  └──────────────┘ │
└─────────────────────────────────────────────────────────┘
```

## Environment Setup

### 1. Development Environment

**Infrastructure:**
- Single EC2 instance (t3.medium)
- RDS PostgreSQL (db.t3.micro)
- ElastiCache Redis (cache.t3.micro)
- S3 bucket for development

**Cost:** ~$150/month

**Setup:**
```bash
# Clone repository
git clone https://github.com/yourorg/translation-earbuds.git
cd translation-earbuds

# Backend setup
cd backend
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
pip install -r requirements.txt

# Environment variables
cp .env.example .env
# Edit .env with development credentials

# Run migrations
alembic upgrade head

# Start server
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

# Mobile app setup
cd ../mobile-app
flutter pub get
flutter run
```

### 2. Staging Environment

**Infrastructure:**
- ECS Fargate (2 tasks, 1 vCPU, 2GB RAM each)
- RDS PostgreSQL (db.t3.small, Multi-AZ)
- ElastiCache Redis (cache.t3.small, 2 nodes)
- S3 bucket + CloudFront
- Application Load Balancer

**Cost:** ~$500/month

**Domain:** staging.translationearbuds.com

### 3. Production Environment

**Infrastructure:**
- ECS Fargate (Auto-scaling: 4-20 tasks, 2 vCPU, 4GB RAM each)
- RDS PostgreSQL (db.r5.xlarge, Multi-AZ, 3 read replicas)
- ElastiCache Redis (cache.r5.large, 6-node cluster)
- S3 bucket + CloudFront (global distribution)
- Application Load Balancer (multi-region)
- WAF (Web Application Firewall)

**Cost:** ~$3,000-8,000/month (depending on traffic)

**Domain:** api.translationearbuds.com

## Infrastructure as Code (Terraform)

### Directory Structure
```
infrastructure/
├── terraform/
│   ├── modules/
│   │   ├── vpc/
│   │   ├── ecs/
│   │   ├── rds/
│   │   ├── redis/
│   │   ├── s3/
│   │   └── monitoring/
│   ├── environments/
│   │   ├── dev/
│   │   ├── staging/
│   │   └── production/
│   └── main.tf
└── kubernetes/  # Alternative to ECS
    ├── deployments/
    ├── services/
    └── ingress/
```

### Sample Terraform Configuration

**VPC Module:**
```hcl
# infrastructure/terraform/modules/vpc/main.tf
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name        = "${var.environment}-vpc"
    Environment = var.environment
  }
}

resource "aws_subnet" "public" {
  count                   = length(var.availability_zones)
  vpc_id                  = aws_vpc.main.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, count.index)
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.environment}-public-subnet-${count.index + 1}"
  }
}

resource "aws_subnet" "private" {
  count             = length(var.availability_zones)
  vpc_id            = aws_vpc.main.id
  cidr_block        = cidrsubnet(var.vpc_cidr, 8, count.index + 10)
  availability_zone = var.availability_zones[count.index]

  tags = {
    Name = "${var.environment}-private-subnet-${count.index + 1}"
  }
}
```

**ECS Module:**
```hcl
# infrastructure/terraform/modules/ecs/main.tf
resource "aws_ecs_cluster" "main" {
  name = "${var.environment}-cluster"

  setting {
    name  = "containerInsights"
    value = "enabled"
  }
}

resource "aws_ecs_task_definition" "api" {
  family                   = "${var.environment}-api"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.task_cpu
  memory                   = var.task_memory
  execution_role_arn       = aws_iam_role.ecs_execution_role.arn
  task_role_arn            = aws_iam_role.ecs_task_role.arn

  container_definitions = jsonencode([
    {
      name      = "api"
      image     = "${var.ecr_repository_url}:${var.image_tag}"
      essential = true
      
      portMappings = [
        {
          containerPort = 8000
          protocol      = "tcp"
        }
      ]

      environment = [
        {
          name  = "ENVIRONMENT"
          value = var.environment
        },
        {
          name  = "DATABASE_URL"
          value = var.database_url
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = "/ecs/${var.environment}/api"
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "ecs"
        }
      }
    }
  ])
}

resource "aws_ecs_service" "api" {
  name            = "${var.environment}-api-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.api.arn
  desired_count   = var.desired_count
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = var.private_subnet_ids
    security_groups  = [aws_security_group.ecs_tasks.id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = var.target_group_arn
    container_name   = "api"
    container_port   = 8000
  }

  depends_on = [var.alb_listener]
}

# Auto Scaling
resource "aws_appautoscaling_target" "ecs_target" {
  max_capacity       = var.max_capacity
  min_capacity       = var.min_capacity
  resource_id        = "service/${aws_ecs_cluster.main.name}/${aws_ecs_service.api.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

resource "aws_appautoscaling_policy" "ecs_policy_cpu" {
  name               = "${var.environment}-cpu-autoscaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.ecs_target.resource_id
  scalable_dimension = aws_appautoscaling_target.ecs_target.scalable_dimension
  service_namespace  = aws_appautoscaling_target.ecs_target.service_namespace

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
    target_value = 70.0
  }
}
```

**RDS Module:**
```hcl
# infrastructure/terraform/modules/rds/main.tf
resource "aws_db_instance" "postgresql" {
  identifier     = "${var.environment}-postgres"
  engine         = "postgres"
  engine_version = "15.3"
  instance_class = var.instance_class

  allocated_storage     = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage
  storage_type          = "gp3"
  storage_encrypted     = true

  db_name  = var.database_name
  username = var.master_username
  password = var.master_password

  multi_az               = var.multi_az
  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.rds.id]

  backup_retention_period = var.backup_retention_period
  backup_window           = "03:00-04:00"
  maintenance_window      = "mon:04:00-mon:05:00"

  enabled_cloudwatch_logs_exports = ["postgresql", "upgrade"]

  deletion_protection = var.deletion_protection
  skip_final_snapshot = var.skip_final_snapshot

  tags = {
    Name        = "${var.environment}-postgres"
    Environment = var.environment
  }
}

# Read Replicas
resource "aws_db_instance" "read_replica" {
  count              = var.read_replica_count
  identifier         = "${var.environment}-postgres-replica-${count.index + 1}"
  replicate_source_db = aws_db_instance.postgresql.identifier
  instance_class     = var.replica_instance_class

  publicly_accessible = false
  skip_final_snapshot = true

  tags = {
    Name        = "${var.environment}-postgres-replica-${count.index + 1}"
    Environment = var.environment
  }
}
```

## CI/CD Pipeline

### GitHub Actions Workflow

```yaml
# .github/workflows/deploy.yml
name: Deploy to AWS

on:
  push:
    branches:
      - main
      - staging
      - develop

env:
  AWS_REGION: us-east-1
  ECR_REPOSITORY: translation-earbuds-api

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Set up Python
        uses: actions/setup-python@v4
        with:
          python-version: '3.11'
      
      - name: Install dependencies
        run: |
          cd backend
          pip install -r requirements.txt
          pip install pytest pytest-cov
      
      - name: Run tests
        run: |
          cd backend
          pytest --cov=app tests/
      
      - name: Upload coverage
        uses: codecov/codecov-action@v3

  build:
    needs: test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Configure AWS credentials
        uses: aws-actions/configure-aws-credentials@v2
        with:
          aws-access-key-id: ${{ secrets.AWS_ACCESS_KEY_ID }}
          aws-secret-access-key: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
          aws-region: ${{ env.AWS_REGION }}
      
      - name: Login to Amazon ECR
        id: login-ecr
        uses: aws-actions/amazon-ecr-login@v1
      
      - name: Build and push Docker image
        env:
          ECR_REGISTRY: ${{ steps.login-ecr.outputs.registry }}
          IMAGE_TAG: ${{ github.sha }}
        run: |
          cd backend
          docker build -t $ECR_REGISTRY/$ECR_REPOSITORY:$IMAGE_TAG .
          docker push $ECR_REGISTRY/$ECR_REPOSITORY:$IMAGE_TAG
          docker tag $ECR_REGISTRY/$ECR_REPOSITORY:$IMAGE_TAG $ECR_REGISTRY/$ECR_REPOSITORY:latest
          docker push $ECR_REGISTRY/$ECR_REPOSITORY:latest

  deploy:
    needs: build
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Configure AWS credentials
        uses: aws-actions/configure-aws-credentials@v2
        with:
          aws-access-key-id: ${{ secrets.AWS_ACCESS_KEY_ID }}
          aws-secret-access-key: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
          aws-region: ${{ env.AWS_REGION }}
      
      - name: Deploy to ECS
        run: |
          aws ecs update-service \
            --cluster production-cluster \
            --service production-api-service \
            --force-new-deployment
      
      - name: Wait for deployment
        run: |
          aws ecs wait services-stable \
            --cluster production-cluster \
            --services production-api-service

  mobile-build:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Set up Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.16.0'
      
      - name: Install dependencies
        run: |
          cd mobile-app
          flutter pub get
      
      - name: Run tests
        run: |
          cd mobile-app
          flutter test
      
      - name: Build iOS
        run: |
          cd mobile-app
          flutter build ios --release --no-codesign
      
      - name: Build Android
        run: |
          cd mobile-app
          flutter build apk --release
```

## Database Migrations

### Alembic Setup

```python
# backend/alembic/env.py
from logging.config import fileConfig
from sqlalchemy import engine_from_config, pool
from alembic import context
from app.database import Base
from app.config import settings

# Import all models
from app.models import user, device, translation, conversation

config = context.config
config.set_main_option("sqlalchemy.url", settings.DATABASE_URL)

fileConfig(config.config_file_name)
target_metadata = Base.metadata

def run_migrations_online():
    connectable = engine_from_config(
        config.get_section(config.config_ini_section),
        prefix="sqlalchemy.",
        poolclass=pool.NullPool,
    )

    with connectable.connect() as connection:
        context.configure(
            connection=connection,
            target_metadata=target_metadata
        )

        with context.begin_transaction():
            context.run_migrations()

run_migrations_online()
```

### Migration Commands

```bash
# Create new migration
alembic revision --autogenerate -m "Add new table"

# Apply migrations
alembic upgrade head

# Rollback migration
alembic downgrade -1

# View migration history
alembic history
```

## Monitoring & Logging

### CloudWatch Setup

**Log Groups:**
- `/ecs/production/api` - Application logs
- `/aws/rds/instance/production-postgres/postgresql` - Database logs
- `/aws/lambda/translation-processor` - Lambda logs

**Metrics:**
- API response time
- Error rate
- Request count
- Database connections
- Cache hit rate
- Translation latency

**Alarms:**
```hcl
resource "aws_cloudwatch_metric_alarm" "high_cpu" {
  alarm_name          = "${var.environment}-high-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ECS"
  period              = "300"
  statistic           = "Average"
  threshold           = "80"
  alarm_description   = "This metric monitors ECS CPU utilization"
  alarm_actions       = [aws_sns_topic.alerts.arn]

  dimensions = {
    ClusterName = aws_ecs_cluster.main.name
    ServiceName = aws_ecs_service.api.name
  }
}

resource "aws_cloudwatch_metric_alarm" "high_error_rate" {
  alarm_name          = "${var.environment}-high-error-rate"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "5XXError"
  namespace           = "AWS/ApplicationELB"
  period              = "60"
  statistic           = "Sum"
  threshold           = "10"
  alarm_description   = "High error rate detected"
  alarm_actions       = [aws_sns_topic.alerts.arn]
}
```

### Prometheus + Grafana

**Docker Compose:**
```yaml
version: '3.8'

services:
  prometheus:
    image: prom/prometheus:latest
    volumes:
      - ./prometheus.yml:/etc/prometheus/prometheus.yml
      - prometheus_data:/prometheus
    ports:
      - "9090:9090"
    command:
      - '--config.file=/etc/prometheus/prometheus.yml'
      - '--storage.tsdb.path=/prometheus'

  grafana:
    image: grafana/grafana:latest
    volumes:
      - grafana_data:/var/lib/grafana
    ports:
      - "3000:3000"
    environment:
      - GF_SECURITY_ADMIN_PASSWORD=admin
    depends_on:
      - prometheus

volumes:
  prometheus_data:
  grafana_data:
```

## Security

### SSL/TLS Certificates

```hcl
# ACM Certificate
resource "aws_acm_certificate" "main" {
  domain_name       = "translationearbuds.com"
  validation_method = "DNS"

  subject_alternative_names = [
    "*.translationearbuds.com",
    "api.translationearbuds.com"
  ]

  lifecycle {
    create_before_destroy = true
  }
}
```

### WAF Rules

```hcl
resource "aws_wafv2_web_acl" "main" {
  name  = "${var.environment}-waf"
  scope = "REGIONAL"

  default_action {
    allow {}
  }

  rule {
    name     = "RateLimitRule"
    priority = 1

    action {
      block {}
    }

    statement {
      rate_based_statement {
        limit              = 2000
        aggregate_key_type = "IP"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "RateLimitRule"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "AWSManagedRulesCommonRuleSet"
    priority = 2

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesCommonRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "AWSManagedRulesCommonRuleSet"
      sampled_requests_enabled   = true
    }
  }
}
```

## Backup & Disaster Recovery

### RDS Automated Backups
- Daily automated backups
- 30-day retention period
- Point-in-time recovery
- Cross-region replication

### S3 Versioning & Lifecycle
```hcl
resource "aws_s3_bucket_versioning" "audio_files" {
  bucket = aws_s3_bucket.audio_files.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "audio_files" {
  bucket = aws_s3_bucket.audio_files.id

  rule {
    id     = "delete-old-versions"
    status = "Enabled"

    noncurrent_version_expiration {
      noncurrent_days = 90
    }
  }

  rule {
    id     = "transition-to-glacier"
    status = "Enabled"

    transition {
      days          = 30
      storage_class = "GLACIER"
    }
  }
}
```

## Cost Optimization

### Reserved Instances
- RDS: 1-year reserved instance (40% savings)
- ElastiCache: 1-year reserved nodes (35% savings)

### Spot Instances
- Use Spot instances for non-critical workloads
- AI model training
- Batch processing

### Auto-Scaling Policies
- Scale down during off-peak hours
- Use predictive scaling
- Set appropriate min/max limits

## Deployment Checklist

### Pre-Deployment
- [ ] Run all tests
- [ ] Update environment variables
- [ ] Review database migrations
- [ ] Check SSL certificates
- [ ] Verify DNS configuration
- [ ] Review security groups
- [ ] Test staging environment

### Deployment
- [ ] Create database backup
- [ ] Run database migrations
- [ ] Deploy new Docker image
- [ ] Update ECS service
- [ ] Verify health checks
- [ ] Monitor error rates
- [ ] Check application logs

### Post-Deployment
- [ ] Smoke tests
- [ ] Performance testing
- [ ] Monitor metrics for 24 hours
- [ ] Update documentation
- [ ] Notify team
- [ ] Create rollback plan

## Rollback Procedure

```bash
# Rollback to previous ECS task definition
aws ecs update-service \
  --cluster production-cluster \
  --service production-api-service \
  --task-definition production-api:PREVIOUS_VERSION

# Rollback database migration
alembic downgrade -1

# Rollback Docker image
aws ecs update-service \
  --cluster production-cluster \
  --service production-api-service \
  --force-new-deployment
```

## Support & Maintenance

### On-Call Rotation
- 24/7 on-call support
- PagerDuty integration
- Escalation procedures

### Maintenance Windows
- Weekly: Sunday 2-4 AM UTC
- Monthly: First Sunday 2-6 AM UTC

### SLA Targets
- Uptime: 99.9%
- API Response Time: < 200ms (p95)
- Error Rate: < 0.1%

## Conclusion

This deployment plan provides a comprehensive, production-ready infrastructure for the Translation Earbuds ecosystem with:
- High availability (Multi-AZ, auto-scaling)
- Security (WAF, SSL, encryption)
- Monitoring (CloudWatch, Prometheus, Grafana)
- CI/CD automation (GitHub Actions)
- Cost optimization (Reserved instances, auto-scaling)
- Disaster recovery (Backups, replication)

The infrastructure is designed to scale from MVP (1,000 users) to enterprise (1M+ users) with minimal changes.
