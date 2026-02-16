# Architecture Overview

## System Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         CLIENT (Browser)                         │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │                   index.html (Dashboard)                  │  │
│  │  ┌──────┐  ┌──────┐  ┌──────┐  ┌──────┐  ┌──────┐      │  │
│  │  │ NLP  │  │  CV  │  │  TS  │  │ Rec  │  │ Anom │      │  │
│  │  │Agent │  │Agent │  │Agent │  │Engine│  │ Det  │      │  │
│  │  └──────┘  └──────┘  └──────┘  └──────┘  └──────┘      │  │
│  └──────────────────────────────────────────────────────────┘  │
└────────┬────────────────────────────────────────────┬───────────┘
         │ HTTP/REST API                    WebSocket │
         ▼                                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    DJANGO ASGI APPLICATION                       │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │                   Daphne / Uvicorn                        │  │
│  │              (ASGI Server - Async HTTP + WS)              │  │
│  └─────────┬────────────────────────────────────┬─────────────┘ │
│            │                                     │               │
│  ┌─────────▼─────────────┐          ┌───────────▼────────────┐ │
│  │    Django Views       │          │  Channels (WebSocket)  │ │
│  │  (REST API Endpoints) │          │      Consumers         │ │
│  │  - start_agent_task   │          │  - TaskConsumer        │ │
│  │  - get_task_status    │          │  - Real-time updates   │ │
│  │  - list_tasks         │          │                        │ │
│  └─────────┬─────────────┘          └────────────────────────┘ │
└────────────┼────────────────────────────────────────────────────┘
             │
             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    SQLAlchemy (Async ORM)                        │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  AsyncEngine + AsyncSession (asyncpg/aiosqlite)          │  │
│  │                                                           │  │
│  │  Models:                                                  │  │
│  │  - AgentTask (id, task_id, agent_name, status,          │  │
│  │               progress, result, metadata, timestamps)    │  │
│  └─────────┬────────────────────────────────────────────────┘  │
└────────────┼────────────────────────────────────────────────────┘
             │
             ▼
┌─────────────────────────────────────────────────────────────────┐
│                      Database (SQLite/PostgreSQL)                │
│                      agents.db / PostgreSQL DB                   │
└─────────────────────────────────────────────────────────────────┘

             ┌─────────────────────────────────────┐
             │                                     │
             ▼                                     │
┌─────────────────────────────────────────────────────────────────┐
│                        REDIS (Message Broker)                    │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  DB 0: Celery Broker (Task Queue)                        │  │
│  │  DB 1: Channels Layer (WebSocket Messages)               │  │
│  └──────────────────────────────────────────────────────────┘  │
└────────────┬────────────────────────────────────────────────────┘
             │
             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    CELERY WORKERS (Background Tasks)             │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  Worker Pool (solo/prefork/gevent)                       │  │
│  │                                                           │  │
│  │  Tasks:                                                   │  │
│  │  1. nlp_sentiment_agent         (15-25s)                │  │
│  │  2. computer_vision_agent        (20-35s)                │  │
│  │  3. time_series_forecasting_agent (30-45s)               │  │
│  │  4. recommendation_engine_agent   (10-20s)                │  │
│  │  5. anomaly_detection_agent      (25-40s)                │  │
│  └──────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
```

## Request Flow

### 1. Starting an Agent Task

```
User Click → HTTP POST /api/tasks/start/
    ↓
Django View (start_agent_task)
    ↓
Create AgentTask record in SQLAlchemy DB
    ↓
Submit task to Celery via Redis
    ↓
Return task_id to client
    ↓
Client connects WebSocket for real-time updates
```

### 2. Task Execution

```
Celery Worker picks up task from Redis
    ↓
Execute agent task (simulate ML processing)
    ↓
For each processing stage:
    ├─ Update task state (PROGRESS)
    ├─ Send WebSocket message via Channels
    └─ Sleep to simulate processing time
    ↓
Complete task (SUCCESS state)
    ↓
Store result in Celery result backend
```

### 3. Status Updates

```
Client polls GET /api/tasks/{task_id}/
    ↓
Django View queries Celery result
    ↓
Update SQLAlchemy database record
    ↓
Return status + progress + result
```

### 4. Real-time Updates (WebSocket)

```
Celery Task sends update
    ↓
channel_layer.group_send("task_{task_id}", message)
    ↓
Redis Channels Layer distributes message
    ↓
TaskConsumer receives message
    ↓
WebSocket sends to browser
    ↓
JavaScript updates progress bar + stage text
```

## Technology Stack

### Backend
- **Django 5.0**: Web framework
- **ASGI**: Async Server Gateway Interface
- **Daphne/Uvicorn**: ASGI servers
- **Channels**: WebSocket support
- **SQLAlchemy 2.0**: Async ORM
- **Celery 5.3**: Distributed task queue
- **Redis**: Message broker + cache

### Frontend
- **Vanilla JavaScript**: No framework overhead
- **CSS Grid/Flexbox**: Modern responsive layout
- **WebSocket API**: Real-time bidirectional communication

### Infrastructure
- **Docker Compose**: Redis containerization
- **SQLite/PostgreSQL**: Database options

## Key Design Patterns

### 1. Async/Await Pattern
```python
async def start_agent_task(request):
    async with async_session_maker() as session:
        agent_task = AgentTask(...)
        session.add(agent_task)
        await session.commit()
```

### 2. Task Queue Pattern
```python
celery_task = AGENT_TASKS[agent_type].apply_async(
    args=[task_id, params.get('input', '')],
    task_id=task_id
)
```

### 3. WebSocket Consumer Pattern
```python
async def task_update(self, event):
    message = event['message']
    await self.send(text_data=json.dumps(message))
```

### 4. Progress Tracking Pattern
```python
for i, stage in enumerate(stages):
    progress = int((i + 1) / len(stages) * 100)
    self.update_state(
        state='PROGRESS',
        meta={'progress': progress, 'stage': stage}
    )
```

## Scalability Considerations

### Horizontal Scaling
- **Django ASGI**: Multiple Daphne/Uvicorn instances behind load balancer
- **Celery Workers**: Scale to N workers across multiple machines
- **Redis**: Redis Cluster or Sentinel for high availability
- **Database**: PostgreSQL with read replicas

### Performance Optimization
- **Connection Pooling**: SQLAlchemy async engine pooling
- **Task Routing**: Route different agent types to specialized workers
- **Result Expiry**: Set TTL on Celery results to prevent memory bloat
- **WebSocket Compression**: Enable permessage-deflate

### Monitoring
- **Celery Flower**: Task monitoring dashboard
- **Redis Monitor**: Track queue depths and memory usage
- **APM Tools**: New Relic, DataDog, or Prometheus
- **Database Metrics**: Query performance and connection pools

## Security Considerations

### Production Checklist
- [ ] Change SECRET_KEY in .env
- [ ] Set DEBUG=False
- [ ] Configure ALLOWED_HOSTS
- [ ] Enable HTTPS/WSS
- [ ] Add authentication/authorization
- [ ] Rate limiting on API endpoints
- [ ] Input validation and sanitization
- [ ] CORS configuration
- [ ] Redis password protection
- [ ] Database connection encryption

## Data Flow Diagram

```
┌────────┐     ┌──────────┐     ┌──────────┐     ┌─────────┐
│ Client │────▶│  Django  │────▶│   Redis  │────▶│ Celery  │
│        │◀────│   ASGI   │◀────│  Broker  │◀────│ Worker  │
└────────┘     └──────────┘     └──────────┘     └─────────┘
    │               │                                   │
    │               ▼                                   ▼
    │          ┌──────────┐                       ┌─────────┐
    │          │SQLAlchemy│                       │  Task   │
    │          │   DB     │                       │Execution│
    │          └──────────┘                       └─────────┘
    │                                                   │
    │                                                   │
    └───────────────────────────────────────────────────┘
                    WebSocket Updates
```

## File Structure

```
demo-app/
├── config/                    # Django configuration
│   ├── settings.py           # Django + ASGI + Celery settings
│   ├── asgi.py              # ASGI application entry point
│   ├── celery.py            # Celery configuration
│   └── urls.py              # URL routing
│
├── agents/                   # Main application
│   ├── models.py            # SQLAlchemy models (async)
│   ├── tasks.py             # Celery tasks (5 agents)
│   ├── views.py             # REST API views
│   ├── consumers.py         # WebSocket consumers
│   └── routing.py           # WebSocket URL routing
│
├── templates/
│   └── index.html           # Frontend dashboard
│
├── requirements.txt          # Python dependencies
├── docker-compose.yml        # Redis container
├── setup.sh                 # Initial setup script
├── start-all.sh             # Start all services
└── stop-all.sh              # Stop all services
```

## Agent Processing Simulation

Each agent simulates a multi-stage ML pipeline:

```python
stages = [
    "Stage 1: Loading data...",
    "Stage 2: Preprocessing...",
    "Stage 3: Running model...",
    "Stage 4: Post-processing...",
    "Stage 5: Generating results..."
]

for i, stage in enumerate(stages):
    # Calculate progress
    progress = (i + 1) / len(stages) * 100
    
    # Send WebSocket update
    channel_layer.group_send(...)
    
    # Update Celery state
    self.update_state(state='PROGRESS', meta={...})
    
    # Simulate processing time
    time.sleep(duration / len(stages))
```

## API Endpoints Summary

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/health/` | Health check |
| POST | `/api/tasks/start/` | Start new agent task |
| GET | `/api/tasks/<task_id>/` | Get task status |
| GET | `/api/tasks/` | List all tasks |
| WS | `/ws/task/<task_id>/` | WebSocket for real-time updates |

## Agent Comparison

| Agent | Duration | Stages | Use Case |
|-------|----------|--------|----------|
| NLP Sentiment | 15-25s | 6 | Text analysis, sentiment scoring |
| Computer Vision | 20-35s | 7 | Object detection, classification |
| Time Series | 30-45s | 8 | Forecasting, trend prediction |
| Recommendation | 10-20s | 6 | Collaborative filtering |
| Anomaly Detection | 25-40s | 7 | Outlier detection, alerting |
