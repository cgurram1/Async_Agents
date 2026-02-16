#!/bin/bash

# Simple script to run all components
# For development only - use proper process manager in production

echo "Starting Django ASGI + SQLAlchemy + Celery Demo App"
echo "==================================================="
echo ""

# Check if Redis is running (using Python - works with Docker Redis)
if ! python -c "
import os
from pathlib import Path
env_file = Path('.env')
if env_file.exists():
    for line in env_file.read_text().splitlines():
        if '=' in line and not line.strip().startswith('#'):
            k, v = line.split('=', 1)
            os.environ.setdefault(k.strip(), v.strip())
import redis
r = redis.from_url(os.environ.get('REDIS_URL', 'redis://localhost:6379/0'))
r.ping()
" 2>/dev/null; then
    echo "❌ Redis is not running!"
    echo "Please start Redis first:"
    echo "  - Using Docker: docker compose up -d redis  (run from demo-app directory)"
    echo "  - Using Homebrew (macOS): brew services start redis"
    echo "  - Using apt (Ubuntu): sudo service redis-server start"
    exit 1
fi

echo "✅ Redis is running"
echo ""

# Initialize database
echo "Initializing database..."
python -c "import asyncio; from agents.models import init_db; asyncio.run(init_db())" 2>/dev/null
python manage.py migrate --noinput 2>/dev/null

echo ""
echo "Starting services..."
echo "-------------------"
echo ""
echo "You need to run these commands in separate terminals:"
echo ""
echo "Terminal 1 - Django ASGI Server:"
echo "  daphne -b 0.0.0.0 -p 8000 config.asgi:application"
echo ""
echo "Terminal 2 - Celery Worker:"
echo "  celery -A config worker --loglevel=info --pool=solo"
echo ""
echo "Terminal 3 - Celery Flower (optional):"
echo "  celery -A config flower --port=5555"
echo ""
echo "Then open: http://localhost:8000"
echo ""
