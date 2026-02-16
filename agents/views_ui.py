"""
UI Views
"""
from django.shortcuts import render


def index(request):
    """
    Main dashboard view
    """
    return render(request, 'index.html')
