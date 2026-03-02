#!/bin/bash
# Deploy Industrial OpenClaw to server
# Run this on your Hetzner server

set -e

echo "🏭 Deploying Industrial OpenClaw..."

# 1. Install Docker if not present
if ! command -v docker &> /dev/null; then
    echo "📦 Installing Docker..."
    curl -fsSL https://get.docker.com | sh
    sudo usermod -aG docker $USER
fi

# 2. Install Docker Compose
if ! command -v docker-compose &> /dev/null; then
    echo "📦 Installing Docker Compose..."
    sudo curl -L "https://github.com/docker/compose/releases/download/v2.24.0/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    sudo chmod +x /usr/local/bin/docker-compose
fi

# 3. Create project directory
echo "📁 Creating project directory..."
sudo mkdir -p /opt/openclaw
cd /opt/openclaw

# 4. Copy files
echo "📂 Copying files..."
# (In practice, you'd git clone or scp these)
# For now, assume files are in current directory

# 5. Set permissions
echo "🔐 Setting permissions..."
sudo chown -R $USER:$USER .

# 6. Set environment variables
if [ ! -f .env ]; then
    echo "⚙️  Creating .env file..."
    cat > .env << EOF
# Required
OPENCLAW_API_KEY=your_api_key_here
POSTGRES_PASSWORD=change_this_secure_password

# Optional
NODE_ENV=production
PORT=3000
EOF
    echo "⚠️  Please edit .env with your actual values!"
fi

# 7. Start services
echo "🚀 Starting services..."
docker-compose up -d

# 8. Show status
echo ""
echo "✅ Deployment complete!"
echo ""
echo "Status:"
docker-compose ps

echo ""
echo "View logs: docker-compose logs -f"
echo "Stop: docker-compose down"
