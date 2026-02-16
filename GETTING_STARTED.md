# Getting Started - Step by Step Guide

## 🎯 What You'll Get

A fully functional async web application with:
- ✅ Django ASGI server with WebSocket support
- ✅ SQLAlchemy async database operations
- ✅ Celery distributed task queue
- ✅ 5 dummy ML agents (10-60 second processing time)
- ✅ Real-time progress updates via WebSocket
- ✅ Modern responsive UI

---

## 📋 Prerequisites

### Required
- **Python 3.10+** (Check: `python3 --version`)
- **Redis** (or Docker for Redis)

### Optional
- **Docker** (for running Redis in container)
- **PostgreSQL** (alternative to SQLite)

---

## 🚀 Installation (5 Minutes)

### Step 1: Navigate to Project
```bash
cd /Users/chandu/JobLessMe/LEAPS/demo-app
```

### Step 2: Run Setup Script
```bash
./setup.sh
```

This will:
- ✅ Create virtual environment (`venv/`)
- ✅ Install all Python dependencies
- ✅ Create `.env` file from template
- ✅ Initialize SQLAlchemy database
- ✅ Run Django migrations
- ✅ Check Redis connection

**Expected output:**
```
🚀 Django ASGI + SQLAlchemy + Celery Demo App Setup
====================================================

✓ Python version: 3.11.x
📦 Creating virtual environment...
✓ Virtual environment created
📥 Installing dependencies...
✓ Dependencies installed
📝 Creating .env file...
✓ .env file created
🗄️  Initializing databases...
✓ Databases initialized
✅ Setup complete!
```

### Step 3: Start Redis

**Option A: Using Docker (Recommended)**
```bash
docker-compose up -d redis
```

**Option B: Local Installation**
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

**Verify Redis is running:**
```bash
redis-cli ping
# Should return: PONG
```

---

## 🎬 Running the Application

### Method 1: Automatic Start (Recommended)

```bash
./start-all.sh
```

This will:
- Start Django ASGI server on port 8000
- Start Celery worker
- Open browser automatically
- Run in background

**To stop:**
```bash
./stop-all.sh
```

### Method 2: Manual Start (3 Terminals)

**Terminal 1: Django ASGI Server**
```bash
cd /Users/chandu/JobLessMe/LEAPS/demo-app
source venv/bin/activate
daphne -b 0.0.0.0 -p 8000 config.asgi:application
```

**Terminal 2: Celery Worker**
```bash
cd /Users/chandu/JobLessMe/LEAPS/demo-app
source venv/bin/activate
celery -A config worker --loglevel=info --pool=solo
```

**Terminal 3: Celery Flower (Optional - Monitoring)**
```bash
cd /Users/chandu/JobLessMe/LEAPS/demo-app
source venv/bin/activate
celery -A config flower --port=5555
```

---

## 🌐 Access the Application

### Main Dashboard
```
http://localhost:8000
```

### Celery Flower (if running)
```
http://localhost:5555
```

---

## 🎮 Using the Application

### 1. Open Dashboard
Navigate to `http://localhost:8000` in your browser.

### 2. Click an Agent Button
Choose from 5 available agents:
- 🗣️ **NLP Sentiment Agent** (15-25s)
- 👁️ **Computer Vision Agent** (20-35s)
- 📈 **Time Series Forecasting** (30-45s)
- 🎯 **Recommendation Engine** (10-20s)
- 🚨 **Anomaly Detection** (25-40s)

### 3. Watch Progress
- Progress bar updates in real-time
- Current stage displayed below progress
- Updates via WebSocket (no page refresh needed)

### 4. View Results
- Results appear in the "Task Results" section below
- Each result shows:
  - Agent name
  - Processing time
  - Detailed JSON output
  - Timestamp

---

## 🧪 Testing the API

### Quick Test
```bash
./test_api.sh
```

### Manual Testing

**Health Check:**
```bash
curl http://localhost:8000/api/health/
```

**Start a Task:**
```bash
curl -X POST http://localhost:8000/api/tasks/start/ \
  -H "Content-Type: application/json" \
  -d '{
    "agent_type": "nlp_sentiment",
    "params": {"input": "This is amazing!"}
  }'
```

**Response:**
```json
{
  "task_id": "550e8400-e29b-41d4-a716-446655440000",
  "agent_type": "nlp_sentiment",
  "status": "started",
  "message": "nlp_sentiment agent started successfully"
}
```

**Check Task Status:**
```bash
curl http://localhost:8000/api/tasks/<task_id>/
```

**List All Tasks:**
```bash
curl http://localhost:8000/api/tasks/
```

---

## 📊 Monitoring

### View Logs

**Django ASGI Logs:**
```bash
tail -f logs/django.log
```

**Celery Worker Logs:**
```bash
tail -f logs/celery.log
```

**Redis Monitor:**
```bash
redis-cli monitor
```

### Celery Flower Dashboard

If you started Flower (Terminal 3):
- Open: `http://localhost:5555`
- View active tasks
- Monitor worker status
- See task history
- Check failure rates

---

## 🔧 Configuration

### Environment Variables

Edit `.env` file to customize:

```bash
# Django
DEBUG=True
SECRET_KEY=your-secret-key-here

# Database (SQLite by default)
DATABASE_URL=sqlite+aiosqlite:///./agents.db

# Or use PostgreSQL
# DATABASE_URL=postgresql+asyncpg://user:pass@localhost/db

# Redis
REDIS_URL=redis://localhost:6379/1
CELERY_BROKER_URL=redis://localhost:6379/0
CELERY_RESULT_BACKEND=redis://localhost:6379/0
```

### Customize Agent Processing Time

Edit `agents/tasks.py`:

```python
# Change duration range
duration = random.randint(15, 25)  # seconds

# Change to fixed time
duration = 20  # always 20 seconds
```

---

## 🐛 Troubleshooting

### Problem: Redis connection refused

**Solution:**
```bash
# Check if Redis is running
redis-cli ping

# Start Redis
docker-compose up -d redis
# OR
brew services start redis  # macOS
```

---

### Problem: Port 8000 already in use

**Solution:**
```bash
# Find and kill process
lsof -ti:8000 | xargs kill -9

# Or use different port
daphne -b 0.0.0.0 -p 8001 config.asgi:application
```

---

### Problem: WebSocket connection failed

**Causes:**
1. Not using Daphne (using `python manage.py runserver`)
2. Redis not running
3. Channels not configured

**Solution:**
1. Use Daphne or Uvicorn (not runserver)
2. Check Redis: `redis-cli ping`
3. Check browser console for errors
4. Restart Django ASGI server

---

### Problem: Celery not processing tasks

**Solution:**
```bash
# Check if worker is running
ps aux | grep celery

# Check Redis connection
redis-cli ping

# Check Celery can see tasks
celery -A config inspect registered

# Restart worker
pkill -f "celery.*config"
celery -A config worker --loglevel=info --pool=solo
```

---

### Problem: Import errors

**Solution:**
```bash
# Reinstall dependencies
source venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt

# Reinitialize database
python -c "import asyncio; from agents.models import init_db; asyncio.run(init_db())"
python manage.py migrate
```

---

### Problem: Tasks stuck in pending

**Causes:**
1. Celery worker not running
2. Redis connection issues
3. Task name mismatch

**Solution:**
```bash
# 1. Check worker is running
celery -A config inspect active

# 2. Check task queue
celery -A config inspect reserved

# 3. Purge queue (if needed)
celery -A config purge

# 4. Restart everything
./stop-all.sh
./start-all.sh
```

---

## 📚 Next Steps

### Learn More
- Read `README.md` for full documentation
- Check `ARCHITECTURE.md` for system design
- Review `PROJECT_SUMMARY.md` for overview

### Customize
1. **Add New Agent:** Edit `agents/tasks.py`
2. **Modify UI:** Edit `templates/index.html`
3. **Add API Endpoints:** Edit `agents/views.py`
4. **Change Database:** Update `DATABASE_URL` in `.env`

### Deploy
See `README.md` section "Production Deployment" for:
- Docker deployment
- Nginx configuration
- SSL/TLS setup
- Scaling strategies

---

## 🎓 Understanding the Stack

### Request Flow
```
User clicks button
    ↓
HTTP POST /api/tasks/start/
    ↓
Django creates AgentTask in SQLAlchemy DB
    ↓
Celery task submitted to Redis queue
    ↓
Celery worker picks up task
    ↓
Task executes with progress updates
    ↓
Updates sent via Channels → WebSocket → Browser
    ↓
Results stored in DB and displayed
```

### Key Technologies
- **ASGI**: Async Python web standard
- **Channels**: Django WebSocket support
- **SQLAlchemy Async**: Async database operations
- **Celery**: Distributed task queue
- **Redis**: Message broker & cache

---

## ✅ Verification Checklist

After setup, verify:

- [ ] Redis is running: `redis-cli ping` returns `PONG`
- [ ] Virtual environment created: `venv/` folder exists
- [ ] Dependencies installed: `pip list` shows Django, Celery, etc.
- [ ] Database initialized: `agents.db` file exists
- [ ] Django server starts without errors
- [ ] Celery worker starts without errors
- [ ] Dashboard loads at http://localhost:8000
- [ ] Can click agent buttons and see progress
- [ ] WebSocket connects (check browser console)
- [ ] Tasks complete and show results

---

## 🆘 Getting Help

### Check Logs
```bash
# Django
tail -f logs/django.log

# Celery
tail -f logs/celery.log

# Redis
redis-cli monitor
```

### Common Commands
```bash
# Stop all
./stop-all.sh

# Start fresh
./stop-all.sh
redis-cli FLUSHALL  # Clear Redis
rm -f agents.db     # Remove database
./setup.sh          # Re-setup
./start-all.sh      # Restart
```

### Debug Mode
```bash
# Run Django with debug output
daphne -v 3 -b 0.0.0.0 -p 8000 config.asgi:application

# Run Celery with debug output
celery -A config worker --loglevel=debug --pool=solo
```

---

## 🎉 Success!

If everything is working:
- ✅ Dashboard loads
- ✅ Buttons trigger tasks
- ✅ Progress updates in real-time
- ✅ Results display correctly

**You're all set!** 🚀

Explore the code, customize it, and build something amazing!

---

**Quick Reference:**
- Setup: `./setup.sh`
- Start: `./start-all.sh`
- Stop: `./stop-all.sh`
- Test: `./test_api.sh`
- View: http://localhost:8000
