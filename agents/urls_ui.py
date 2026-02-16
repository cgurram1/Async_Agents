"""
UI URL configuration
"""
from django.urls import path
from . import views_ui

urlpatterns = [
    path('', views_ui.index, name='index'),
]
