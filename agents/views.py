"""
API Views for agent task management
Uses plain Django async views (Django awaits them correctly).
"""
import uuid
import json
from datetime import datetime
from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt
from django.views.decorators.http import require_http_methods
from celery.result import AsyncResult
from sqlalchemy import select

from .models import AgentTask, async_session_maker
from .tasks import (
    nlp_sentiment_agent,
    computer_vision_agent,
    time_series_forecasting_agent,
    recommendation_engine_agent,
    anomaly_detection_agent
)


AGENT_TASKS = {
    'nlp_sentiment': nlp_sentiment_agent,
    'computer_vision': computer_vision_agent,
    'time_series': time_series_forecasting_agent,
    'recommendation': recommendation_engine_agent,
    'anomaly_detection': anomaly_detection_agent,
}


@csrf_exempt
@require_http_methods(["POST"])
async def start_agent_task(request):
    """
    Start a new agent task
    """
    try:
        body = json.loads(request.body) if request.body else {}
    except json.JSONDecodeError:
        return JsonResponse({'error': 'Invalid JSON'}, status=400)

    agent_type = body.get('agent_type')
    params = body.get('params', {})
    
    if agent_type not in AGENT_TASKS:
        return JsonResponse({'error': 'Invalid agent type'}, status=400)
    
    # Generate unique task ID
    task_id = str(uuid.uuid4())
    
    # Create database record
    async with async_session_maker() as session:
        agent_task = AgentTask(
            task_id=task_id,
            agent_name=agent_type,
            status='pending',
            progress=0.0,
            task_metadata=params
        )
        session.add(agent_task)
        await session.commit()
    
    # Start Celery task
    AGENT_TASKS[agent_type].apply_async(
        args=[task_id, params.get('input', '')],
        task_id=task_id
    )
    
    return JsonResponse({
        'task_id': task_id,
        'agent_type': agent_type,
        'status': 'started',
        'message': f'{agent_type} agent started successfully'
    })


@require_http_methods(["GET"])
async def get_task_status(request, task_id):
    """
    Get the status of a task
    """
    # Check Celery task status
    celery_task = AsyncResult(task_id)
    
    # Get database record
    async with async_session_maker() as session:
        result = await session.execute(
            select(AgentTask).where(AgentTask.task_id == task_id)
        )
        agent_task = result.scalar_one_or_none()
        
        if not agent_task:
            return JsonResponse({'error': 'Task not found'}, status=404)
        
        response_data = {
            'task_id': task_id,
            'agent_name': agent_task.agent_name,
            'status': celery_task.state.lower(),
            'progress': 0,
            'result': None
        }
        
        if celery_task.state == 'PROGRESS':
            response_data['progress'] = celery_task.info.get('progress', 0)
            response_data['stage'] = celery_task.info.get('stage', '')
        elif celery_task.state == 'SUCCESS':
            response_data['status'] = 'completed'
            response_data['progress'] = 100
            response_data['result'] = json.loads(celery_task.result) if celery_task.result else None
            
            # Update database
            agent_task.status = 'completed'
            agent_task.progress = 100.0
            agent_task.result = celery_task.result
            agent_task.completed_at = datetime.utcnow()
            await session.commit()
        elif celery_task.state == 'FAILURE':
            response_data['status'] = 'failed'
            response_data['error'] = str(celery_task.info)
            
            agent_task.status = 'failed'
            agent_task.result = str(celery_task.info)
            await session.commit()
        
        return JsonResponse(response_data)


@require_http_methods(["GET"])
async def list_tasks(request):
    """
    List all tasks
    """
    async with async_session_maker() as session:
        result = await session.execute(
            select(AgentTask).order_by(AgentTask.created_at.desc()).limit(50)
        )
        tasks = result.scalars().all()
        
        return JsonResponse({
            'tasks': [task.to_dict() for task in tasks]
        })


@require_http_methods(["GET"])
def health_check(request):
    """
    Health check endpoint
    """
    return JsonResponse({
        'status': 'healthy',
        'timestamp': datetime.utcnow().isoformat()
    })
