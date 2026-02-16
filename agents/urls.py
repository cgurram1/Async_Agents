"""
API URL configuration
"""
from django.urls import path
from . import views

urlpatterns = [
    path('health/', views.health_check, name='health_check'),
    path('tasks/start/', views.start_agent_task, name='start_task'),
    path('tasks/<str:task_id>/', views.get_task_status, name='task_status'),
    path('tasks/', views.list_tasks, name='list_tasks'),
]
