#!/bin/bash

echo "🚀 Django ASGI + SQLAlchemy + Celery Demo App Setup"
echo "===================================================="
echo ""

# Check Python version
PYTHON_VERSION=$(python3 --version 2>&1 | awk '{print $2}')
echo "✓ Python version: $PYTHON_VERSION"

# Create virtual environment if it doesn't exist
if [ ! -d "venv" ]; then
    echo "📦 Creating virtual environment..."
    python3 -m venv venv
    echo "✓ Virtual environment created"
else
    echo "✓ Virtual environment already exists"
fi

# Activate virtual environment
echo "🔧 Activating virtual environment..."
source venv/bin/activate

# Install dependencies
echo "📥 Installing dependencies..."
pip install --upgrade pip > /dev/null 2>&1
pip install -r requirements.txt

echo "✓ Dependencies installed"
echo ""

# Copy .env file if it doesn't exist
if [ ! -f ".env" ]; then
    echo "📝 Creating .env file..."
    cp .env.example .env
    echo "✓ .env file created"
else
    echo "✓ .env file already exists"
fi

# Check if Redis is running (using Python - works with Docker Redis)
echo ""
echo "🔍 Checking Redis..."
if python -c "
import os
from pathlib import Path
# Load .env if present
env_file = Path('.env')
if env_file.exists():
    for line in env_file.read_text().splitlines():
        if '=' in line and not line.strip().startswith('#'):
            k, v = line.split('=', 1)
            os.environ.setdefault(k.strip(), v.strip())
url = os.environ.get('REDIS_URL', 'redis://localhost:6379/0')
import redis
r = redis.from_url(url)
r.ping()
" 2>/dev/null; then
    echo "✓ Redis is running"
else
    echo "⚠️  Redis is not running!"
    echo ""
    echo "Please start Redis using one of these methods:"
    echo "  - Docker: docker compose up -d redis  (run from demo-app directory)"
    echo "  - Homebrew (macOS): brew services start redis"
    echo "  - apt (Ubuntu): sudo service redis-server start"
    echo ""
    echo "After starting Redis, run this script again."
    exit 1
fi

# Initialize database
echo ""
echo "🗄️  Initializing databases..."
python -c "import asyncio; from agents.models import init_db; asyncio.run(init_db())" 2>/dev/null
python manage.py migrate --noinput > /dev/null 2>&1
echo "✓ Databases initialized"

echo ""
echo "✅ Setup complete!"
echo ""
echo "To start the application, run these commands in separate terminals:"
echo ""
echo "Terminal 1 - Django ASGI Server:"
echo "  cd /Users/chandu/JobLessMe/LEAPS/demo-app"
echo "  source venv/bin/activate"
echo "  daphne -b 0.0.0.0 -p 8000 config.asgi:application"
echo ""
echo "Terminal 2 - Celery Worker:"
echo "  cd /Users/chandu/JobLessMe/LEAPS/demo-app"
echo "  source venv/bin/activate"
echo "  celery -A config worker --loglevel=info --pool=solo"
echo ""
echo "Then open: http://localhost:8000"
echo ""
