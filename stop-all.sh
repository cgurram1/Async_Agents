#!/bin/bash

echo "🛑 Stopping all services..."

# Kill Django ASGI server
pkill -f "daphne.*config.asgi"
if [ $? -eq 0 ]; then
    echo "✓ Django ASGI server stopped"
fi

# Kill Celery worker
pkill -f "celery.*config"
if [ $? -eq 0 ]; then
    echo "✓ Celery worker stopped"
fi

# Kill Celery Flower (if running)
pkill -f "celery.*flower"
if [ $? -eq 0 ]; then
    echo "✓ Celery Flower stopped"
fi

echo ""
echo "✅ All services stopped"
