# Industrial OpenClaw 🏭

**Production-ready, self-healing, secure OpenClaw deployment.**

## Features

- ✅ **Self-Healing** - Auto-restart on crash
- ✅ **Health Monitoring** - Built-in health checks
- ✅ **Watchdog** - Monitors and alerts
- ✅ **Daily Backups** - Automatic snapshots
- ✅ **Security Hardened** - Non-root user, read-only where possible
- ✅ **Resource Limits** - Prevents runaway usage
- ✅ **Log Rotation** - Prevents disk full

## Quick Start

### 1. Deploy to Server

```bash
# On your Hetzner server:
chmod +x deploy.sh
./deploy.sh
```

### 2. Configure

Edit `.env` with your settings:
```bash
OPENCLAW_API_KEY=your_key_here
POSTGRES_PASSWORD=secure_password_here
```

### 3. Access

```bash
# View logs
docker-compose logs -f

# Check status
docker-compose ps

# Restart
docker-compose restart
```

## Architecture

```
┌─────────────────────────────────────────────┐
│            Industrial OpenClaw               │
├─────────────────────────────────────────────┤
│  ┌──────────────────────────────────────┐  │
│  │     openclaw (Main App)              │  │
│  │     - Healthcheck enabled             │  │
│  │     - Auto-restart unless-stopped     │  │
│  │     - Resource limits (2CPU, 2GB)     │  │
│  └──────────────────────────────────────┘  │
│                                             │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  │
│  │ postgres │  │ watchdog │  │  backup  │  │
│  │   DB     │  │ monitor  │  │  daily   │  │
│  └──────────┘  └──────────┘  └──────────┘  │
└─────────────────────────────────────────────┘
```

## Services

| Service | Description | Restart Policy |
|---------|-------------|---------------|
| `openclaw` | Main application | unless-stopped |
| `postgres` | Database | unless-stopped |
| `watchdog` | Health monitor | unless-stopped |
| `backup` | Daily backups | unless-stopped |

## Commands

```bash
# Start all services
docker-compose up -d

# View logs
docker-compose logs -f

# Stop all services
docker-compose down

# Restart a service
docker-compose restart openclaw

# Check health
docker inspect openclaw-industrial --format='{{.State.Health.Status}}'

# Access shell
docker exec -it openclaw-industrial /bin/bash
```

## Backup & Restore

### Manual Backup
```bash
docker-compose exec backup tar -czf /backups/manual-$(date +%Y%m%d).tar.gz /data
```

### Restore
```bash
docker-compose down
docker-compose run --rm backup tar -xzf /backups/openclaw-20260101.tar.gz -C /
docker-compose up -d
```

## Security

- Runs as non-root user (`openclaw`)
- Network isolation via Docker bridge
- Resource limits prevent DoS
- No sensitive data in logs

## Troubleshooting

### Service won't start
```bash
docker-compose logs openclaw
```

### Health check failing
```bash
docker inspect openclaw-industrial | grep -A 10 Health
```

### Reset everything
```bash
docker-compose down -v  # WARNING: Deletes all data
```
