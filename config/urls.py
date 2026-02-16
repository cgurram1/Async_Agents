"""
URL configuration for demo-app project.
"""
from django.contrib import admin
from django.urls import path, include

urlpatterns = [
    path('admin/', admin.site.urls),
    path('api/', include('agents.urls')),
    path('', include('agents.urls_ui')),
]
