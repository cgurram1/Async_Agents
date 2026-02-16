# Django ASGI + SQLAlchemy + Celery Demo App

A fully async demo application showcasing Django ASGI, SQLAlchemy (async), and Celery worker nodes with 5 dummy ML agent simulators.

## Features

- ✅ **Django ASGI** with Daphne/Uvicorn for async HTTP handling
- ✅ **Channels** for WebSocket real-time updates
- ✅ **SQLAlchemy 2.0** with async support (asyncpg/aiosqlite)
- ✅ **Celery** for distributed task processing
- ✅ **Redis** as message broker and result backend
- ✅ **5 Dummy Agent Tasks** simulating ML models (10-60 seconds):
  - 🗣️ NLP Sentiment Analysis (15-25s)
  - 👁️ Computer Vision Object Detection (20-35s)
  - 📈 Time Series Forecasting (30-45s)
  - 🎯 Recommendation Engine (10-20s)
  - 🚨 Anomaly Detection (25-40s)

## Architecture

```
┌─────────────┐      ┌──────────────┐      ┌────────────┐
│   Browser   │◄────►│ Django ASGI  │◄────►│ SQLAlchemy │
│  (WebSocket)│      │  (Channels)  │      │   (Async)  │
└─────────────┘      └──────────────┘      └────────────┘
                            │
                            ▼
                     ┌──────────────┐
                     │    Redis     │
                     │  (Broker)    │
                     └──────────────┘
                            │
                            ▼
                     ┌──────────────┐
                     │    Celery    │
                     │   Workers    │
                     └──────────────┘
```

## Installation

### 1. Prerequisites

- Python 3.10+
- Redis (or Docker)
- Node.js (optional, for development)

### 2. Setup

```bash
# Create virtual environment
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Copy environment file
cp .env.example .env

# Start Redis (using Docker)
docker-compose up -d redis

# Or install Redis locally
# macOS: brew install redis && brew services start redis
# Ubuntu: sudo apt install redis-server && sudo service redis-server start
# Windows: Download from https://redis.io/download
```

### 3. Initialize Database

```bash
# Initialize SQLAlchemy database
python -c "import asyncio; from agents.models import init_db; asyncio.run(init_db())"

# Run Django migrations (for admin/auth)
python manage.py migrate

# Create superuser (optional)
python manage.py createsuperuser
```

## Running the Application

You need to run **3 separate terminals**:

### Terminal 1: Django ASGI Server

```bash
# Using Daphne
daphne -b 0.0.0.0 -p 8000 config.asgi:application

# OR using Uvicorn
uvicorn config.asgi:application --host 0.0.0.0 --port 8000 --reload
```

### Terminal 2: Celery Worker

```bash
celery -A config worker --loglevel=info --pool=solo
```

> **Note**: Use `--pool=solo` on Windows. On Linux/macOS, you can use `--pool=prefork` or `--pool=gevent`

### Terminal 3: Celery Flower (Optional - Monitoring UI)

```bash
celery -A config flower --port=5555
```

## Usage

1. Open browser: http://localhost:8000
2. Click any of the 5 agent buttons
3. Watch real-time progress updates via WebSocket
4. See results displayed below

### API Endpoints

- `GET /api/health/` - Health check
- `POST /api/tasks/start/` - Start new agent task
- `GET /api/tasks/<task_id>/` - Get task status
- `GET /api/tasks/` - List all tasks

### WebSocket

- `ws://localhost:8000/ws/task/<task_id>/` - Real-time task updates

## Example API Usage

### Start a Task

```bash
curl -X POST http://localhost:8000/api/tasks/start/ \
  -H "Content-Type: application/json" \
  -d '{
    "agent_type": "nlp_sentiment",
    "params": {"input": "This is amazing!"}
  }'
```

Response:
```json
{
  "task_id": "550e8400-e29b-41d4-a716-446655440000",
  "agent_type": "nlp_sentiment",
  "status": "started",
  "message": "nlp_sentiment agent started successfully"
}
```

### Check Task Status

```bash
curl http://localhost:8000/api/tasks/550e8400-e29b-41d4-a716-446655440000/
```

Response:
```json
{
  "task_id": "550e8400-e29b-41d4-a716-446655440000",
  "agent_name": "nlp_sentiment",
  "status": "completed",
  "progress": 100,
  "result": {
    "agent": "NLP Sentiment Analysis",
    "sentiment": "positive",
    "confidence": 0.94,
    "processed_at": "2024-02-15T10:30:45.123Z",
    "processing_time": "18s"
  }
}
```

## Agent Details

### 1. NLP Sentiment Agent (15-25s)
Simulates sentiment analysis on text using deep learning models.

**Stages:**
- Initializing NLP model
- Tokenizing input text
- Extracting features
- Running sentiment analysis
- Computing confidence scores
- Generating report

### 2. Computer Vision Agent (20-35s)
Simulates object detection and classification in images.

**Stages:**
- Loading image
- Preprocessing image
- Extracting features with CNN
- Running object detection
- Classifying objects
- Generating bounding boxes
- Post-processing results

### 3. Time Series Forecasting Agent (30-45s)
Simulates LSTM-based time series prediction.

**Stages:**
- Loading historical data
- Data preprocessing and cleaning
- Feature engineering
- Training LSTM model
- Validating model
- Generating forecasts
- Computing confidence intervals
- Finalizing predictions

### 4. Recommendation Engine (10-20s)
Simulates collaborative filtering for personalized recommendations.

**Stages:**
- Fetching user profile
- Loading user history
- Computing similarity matrix
- Running collaborative filtering
- Generating recommendations
- Ranking results

### 5. Anomaly Detection Agent (25-40s)
Simulates autoencoder-based anomaly detection.

**Stages:**
- Loading dataset
- Normalizing data
- Training autoencoder
- Computing reconstruction errors
- Identifying anomalies
- Clustering anomalies
- Generating anomaly report

## Project Structure

```
demo-app/
├── config/                 # Django project configuration
│   ├── __init__.py
│   ├── settings.py        # Django settings (ASGI, Celery, etc.)
│   ├── asgi.py           # ASGI application
│   ├── celery.py         # Celery configuration
│   └── urls.py           # URL routing
├── agents/                # Main application
│   ├── __init__.py
│   ├── models.py         # SQLAlchemy models
│   ├── tasks.py          # Celery tasks (5 agents)
│   ├── views.py          # API views
│   ├── views_ui.py       # UI views
│   ├── urls.py           # API URLs
│   ├── urls_ui.py        # UI URLs
│   ├── consumers.py      # WebSocket consumers
│   └── routing.py        # WebSocket routing
├── templates/
│   └── index.html        # Frontend dashboard
├── static/               # Static files (CSS, JS)
├── manage.py             # Django management script
├── requirements.txt      # Python dependencies
├── docker-compose.yml    # Redis/PostgreSQL containers
├── .env.example          # Environment variables template
└── README.md            # This file
```

## Technology Stack

- **Backend**: Django 5.0 + ASGI
- **WebSocket**: Django Channels + Channels-Redis
- **Database**: SQLAlchemy 2.0 (async) with SQLite/PostgreSQL
- **Task Queue**: Celery 5.3 + Redis
- **Frontend**: Vanilla JavaScript + Modern CSS
- **Server**: Daphne / Uvicorn

## Development

### Running Tests

```bash
python manage.py test
```

### Database Migrations

```bash
# Django ORM migrations (for admin/auth)
python manage.py makemigrations
python manage.py migrate

# SQLAlchemy migrations (for agent tasks)
# You can use Alembic if needed
```

### Monitoring

- **Celery Flower**: http://localhost:5555
- **Django Admin**: http://localhost:8000/admin

## Troubleshooting

### Redis Connection Error

Make sure Redis is running:
```bash
# Check if Redis is running
redis-cli ping
# Should return: PONG

# Or start Redis with Docker
docker-compose up -d redis
```

### WebSocket Connection Failed

1. Make sure you're using Daphne or Uvicorn (not `runserver`)
2. Check CHANNEL_LAYERS in settings.py
3. Verify Redis is accessible

### Celery Worker Not Processing Tasks

1. Check if worker is running: `celery -A config inspect active`
2. Verify CELERY_BROKER_URL in settings
3. Check Celery logs for errors

### Port Already in Use

```bash
# Kill process on port 8000
lsof -ti:8000 | xargs kill -9

# Or use a different port
daphne -b 0.0.0.0 -p 8001 config.asgi:application
```

## Production Deployment

For production, consider:

1. Use PostgreSQL instead of SQLite
2. Use Gunicorn + Uvicorn workers for ASGI
3. Setup Nginx as reverse proxy
4. Use Redis Sentinel for high availability
5. Enable SSL/TLS
6. Configure proper logging
7. Use environment variables for secrets
8. Setup monitoring (Prometheus, Grafana)
9. Use Docker/Kubernetes for orchestration

## License

MIT License

## Author

Demo Application
