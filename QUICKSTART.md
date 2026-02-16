# Quick Start Guide

## 1. Install Dependencies

```bash
cd demo-app
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
pip install -r requirements.txt
```

## 2. Start Redis

### Option A: Using Docker (Recommended)
```bash
docker-compose up -d redis
```

### Option B: Local Redis
```bash
# macOS
brew install redis
brew services start redis

# Ubuntu/Debian
sudo apt install redis-server
sudo service redis-server start

# Windows
# Download from: https://redis.io/download
```

## 3. Copy Environment File
```bash
cp .env.example .env
```

## 4. Initialize Database
```bash
# Initialize SQLAlchemy database
python -c "import asyncio; from agents.models import init_db; asyncio.run(init_db())"

# Run Django migrations
python manage.py migrate
```

## 5. Run the Application

Open **3 separate terminals**:

### Terminal 1: Django ASGI Server
```bash
cd demo-app
source venv/bin/activate
daphne -b 0.0.0.0 -p 8000 config.asgi:application
```

### Terminal 2: Celery Worker
```bash
cd demo-app
source venv/bin/activate
celery -A config worker --loglevel=info --pool=solo
```

### Terminal 3: Celery Flower (Optional - Monitoring)
```bash
cd demo-app
source venv/bin/activate
celery -A config flower --port=5555
```

## 6. Open Browser

- **Main App**: http://localhost:8000
- **Flower Dashboard**: http://localhost:5555 (if running)

## 7. Test the Agents

Click any of the 5 agent buttons:
- 🗣️ **NLP Sentiment Agent** (15-25s)
- 👁️ **Computer Vision Agent** (20-35s)
- 📈 **Time Series Forecasting** (30-45s)
- 🎯 **Recommendation Engine** (10-20s)
- 🚨 **Anomaly Detection** (25-40s)

Watch the real-time progress and see results!

## Troubleshooting

### "Connection refused" on Redis
```bash
# Check if Redis is running
redis-cli ping
# Should return: PONG
```

### "Port 8000 already in use"
```bash
# Kill process on port 8000
lsof -ti:8000 | xargs kill -9
```

### Celery not picking up tasks
1. Make sure Redis is running
2. Restart Celery worker
3. Check logs for errors

### WebSocket connection failed
- Make sure you're using Daphne (not `python manage.py runserver`)
- Check browser console for errors

## API Testing

```bash
# Start a task
curl -X POST http://localhost:8000/api/tasks/start/ \
  -H "Content-Type: application/json" \
  -d '{"agent_type": "nlp_sentiment", "params": {"input": "test"}}'

# Check task status
curl http://localhost:8000/api/tasks/<task_id>/

# List all tasks
curl http://localhost:8000/api/tasks/
```

## Next Steps

- Modify agent processing times in `agents/tasks.py`
- Customize UI in `templates/index.html`
- Add new agents in `agents/tasks.py`
- Deploy to production (see README.md)
