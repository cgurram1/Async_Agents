"""
WebSocket consumers for real-time task updates
"""
import json
from channels.generic.websocket import AsyncWebsocketConsumer


class TaskConsumer(AsyncWebsocketConsumer):
    async def connect(self):
        self.task_id = self.scope['url_route']['kwargs']['task_id']
        self.group_name = f'task_{self.task_id}'

        # Join task group
        await self.channel_layer.group_add(
            self.group_name,
            self.channel_name
        )

        await self.accept()

    async def disconnect(self, close_code):
        # Leave task group
        await self.channel_layer.group_discard(
            self.group_name,
            self.channel_name
        )

    async def receive(self, text_data):
        # Echo back for testing
        await self.send(text_data=json.dumps({
            'type': 'echo',
            'message': text_data
        }))

    async def task_update(self, event):
        """
        Receive message from task group
        """
        message = event['message']

        # Send message to WebSocket
        await self.send(text_data=json.dumps(message))
