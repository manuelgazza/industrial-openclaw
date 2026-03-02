# Industrial OpenClaw Dockerfile
# Production-ready with security hardening

FROM node:22-alpine

# Install dependencies
RUN apk add --no-cache \
    bash \
    curl \
    wget \
    openssl \
    tzdata

# Create non-root user (security)
RUN adduser -D -s /bin/bash -u 1000 openclaw

WORKDIR /home/openclaw

# Copy startup script
COPY start.sh /home/openclaw/start.sh
RUN chmod +x /home/openclaw/start.sh

# Create required directories
RUN mkdir -p /home/openclaw/data /home/openclaw/logs /home/openclaw/workspace

# Set ownership
RUN chown -R openclaw:openclaw /home/openclaw

# Switch to non-root user
USER openclaw

# HEALTHCHECK - verifies the agent is responding
# Note: This assumes OpenClaw exposes a /health endpoint
# You'll need to ensure your OpenClaw instance has this endpoint
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD wget -q --spider http://localhost:3000/health || exit 1

# Expose port
EXPOSE 3000

# Default command
CMD ["/home/openclaw/start.sh"]
