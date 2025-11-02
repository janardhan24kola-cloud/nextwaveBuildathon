# Redis Setup Guide for Email Queue

## Option 1: Local Redis (Recommended for Development)

### Windows Installation

#### Using WSL2 (Windows Subsystem for Linux)
```bash
# Install Redis in WSL2
wsl
sudo apt update
sudo apt install redis-server
redis-server
```

#### Using Docker (Easiest)
```bash
# Run Redis in Docker
docker run -d -p 6379:6379 --name redis redis:latest

# Or using Docker Compose (create docker-compose.yml):
version: '3.8'
services:
  redis:
    image: redis:latest
    ports:
      - "6379:6379"
    volumes:
      - redis-data:/data

volumes:
  redis-data:
```

#### Using Chocolatey (Windows Package Manager)
```powershell
# Install Chocolatey if you don't have it
# Then install Redis
choco install redis-64 -y

# Start Redis service
redis-server
```

#### Using Memurai (Windows Native Redis Alternative)
Download from: https://www.memurai.com/
- Free for development
- Windows native, no WSL needed

### Add to .env
```env
REDIS_HOST=localhost
REDIS_PORT=6379
# REDIS_PASSWORD=  # Leave empty for local development
```

---

## Option 2: Cloud Redis (Recommended for Production)

### Upstash Redis (Free Tier Available)
1. Sign up at https://upstash.com/
2. Create a new Redis database
3. Copy the connection details
4. Add to .env:
```env
REDIS_HOST=your-upstash-redis-host.upstash.io
REDIS_PORT=6379
REDIS_PASSWORD=your-upstash-redis-password
```

### Redis Cloud (Free Tier Available)
1. Sign up at https://redis.com/try-free/
2. Create a new database
3. Copy the connection details
4. Add to .env:
```env
REDIS_HOST=your-redis-cloud-host.redis.cloud
REDIS_PORT=12345
REDIS_PASSWORD=your-redis-cloud-password
```

### AWS ElastiCache / Azure Cache / GCP Memorystore
Use your cloud provider's Redis service for production deployments.

---

## Quick Start (Local with Docker)

If you have Docker installed, the easiest way is:

```powershell
docker run -d -p 6379:6379 --name redis redis:latest
```

Then add to `backend/.env`:
```env
REDIS_HOST=localhost
REDIS_PORT=6379
```

Restart your server and the email queue will be enabled!

---

## Verify Redis is Running

```powershell
# If using Docker
docker ps | findstr redis

# If using WSL
wsl redis-cli ping
# Should return: PONG
```

---

## After Setup

1. Add Redis configuration to `backend/.env`
2. Restart your backend server
3. You should see: `✓ Email queue worker started`

## Benefits of Email Queue

- **Reliability**: Jobs are persisted, won't be lost if server restarts
- **Retry Logic**: Failed emails are automatically retried
- **Rate Limiting**: Prevents hitting email service limits
- **Monitoring**: Track queue stats via `/api/scrapers/queue-stats`
- **Dead Letter Queue**: Failed emails are stored for investigation

