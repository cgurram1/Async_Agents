#!/bin/bash

# This script starts all services using background processes
# For development only - use proper process manager in production

echo "🚀 Starting Django ASGI + SQLAlchemy + Celery Demo App"
echo "======================================================"

# Check if virtual environment exists
if [ ! -d "venv" ]; then
    echo "❌ Virtual environment not found!"
    echo "Run ./setup.sh first"
    exit 1
fi

# Activate virtual environment
source venv/bin/activate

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
    echo "Start Redis with: docker compose up -d redis  (run from demo-app directory)"
    exit 1
fi

# Create logs directory
mkdir -p logs

# Kill any existing processes
pkill -f "daphne.*config.asgi"
pkill -f "celery.*config"

echo ""
echo "Starting services..."
echo ""

# Start Django ASGI server
echo "1️⃣  Starting Django ASGI server on port 8000..."
daphne -b 0.0.0.0 -p 8000 config.asgi:application > logs/django.log 2>&1 &
DJANGO_PID=$!
echo "   PID: $DJANGO_PID"

# Wait a moment
sleep 2

# Start Celery worker
echo "2️⃣  Starting Celery worker..."
# --pool=solo would run one task at a time; default prefork allows concurrent agents
celery -A config worker --loglevel=info > logs/celery.log 2>&1 &
CELERY_PID=$!
echo "   PID: $CELERY_PID"

# Wait a moment
sleep 2

echo ""
echo "✅ All services started!"
echo ""
echo "Services:"
echo "  - Django ASGI: http://localhost:8000 (PID: $DJANGO_PID)"
echo "  - Celery Worker: PID $CELERY_PID"
echo ""
echo "Logs:"
echo "  - Django: tail -f logs/django.log"
echo "  - Celery: tail -f logs/celery.log"
echo ""
echo "To stop all services, run: ./stop-all.sh"
echo ""
echo "Opening browser in 3 seconds..."
sleep 3

# Open browser (macOS)
if [[ "$OSTYPE" == "darwin"* ]]; then
    open http://localhost:8000
else
    echo "Open http://localhost:8000 in your browser"
fi
