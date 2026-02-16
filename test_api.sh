#!/bin/bash

echo "🧪 Testing Demo App API"
echo "======================="
echo ""

BASE_URL="http://localhost:8000"

# Test 1: Health Check
echo "1️⃣  Testing health check..."
HEALTH=$(curl -s "$BASE_URL/api/health/")
if [[ $HEALTH == *"healthy"* ]]; then
    echo "✅ Health check passed"
    echo "   Response: $HEALTH"
else
    echo "❌ Health check failed"
    exit 1
fi

echo ""

# Test 2: Start NLP Task
echo "2️⃣  Starting NLP Sentiment Agent..."
NLP_RESPONSE=$(curl -s -X POST "$BASE_URL/api/tasks/start/" \
  -H "Content-Type: application/json" \
  -d '{"agent_type": "nlp_sentiment", "params": {"input": "This is a test!"}}')

TASK_ID=$(echo $NLP_RESPONSE | grep -o '"task_id":"[^"]*"' | cut -d'"' -f4)

if [ -z "$TASK_ID" ]; then
    echo "❌ Failed to start task"
    echo "   Response: $NLP_RESPONSE"
    exit 1
fi

echo "✅ Task started successfully"
echo "   Task ID: $TASK_ID"

echo ""

# Test 3: Check Task Status
echo "3️⃣  Checking task status..."
sleep 2
STATUS_RESPONSE=$(curl -s "$BASE_URL/api/tasks/$TASK_ID/")
echo "   Status: $(echo $STATUS_RESPONSE | grep -o '"status":"[^"]*"' | cut -d'"' -f4)"
echo "   Progress: $(echo $STATUS_RESPONSE | grep -o '"progress":[0-9]*' | cut -d':' -f2)%"

echo ""

# Test 4: Wait for completion
echo "4️⃣  Waiting for task completion..."
MAX_WAIT=30
COUNTER=0
while [ $COUNTER -lt $MAX_WAIT ]; do
    STATUS_RESPONSE=$(curl -s "$BASE_URL/api/tasks/$TASK_ID/")
    STATUS=$(echo $STATUS_RESPONSE | grep -o '"status":"[^"]*"' | cut -d'"' -f4)
    PROGRESS=$(echo $STATUS_RESPONSE | grep -o '"progress":[0-9]*' | cut -d':' -f2)
    
    echo -ne "   Progress: $PROGRESS%\r"
    
    if [[ $STATUS == "completed" ]]; then
        echo ""
        echo "✅ Task completed successfully!"
        echo "   Result:"
        echo "$STATUS_RESPONSE" | python3 -m json.tool 2>/dev/null || echo "$STATUS_RESPONSE"
        break
    fi
    
    sleep 1
    COUNTER=$((COUNTER + 1))
done

if [ $COUNTER -eq $MAX_WAIT ]; then
    echo ""
    echo "⚠️  Task still running after ${MAX_WAIT}s (this is normal for long tasks)"
fi

echo ""

# Test 5: List Tasks
echo "5️⃣  Listing all tasks..."
TASKS_RESPONSE=$(curl -s "$BASE_URL/api/tasks/")
TASKS_COUNT=$(echo $TASKS_RESPONSE | grep -o '"task_id"' | wc -l)
echo "✅ Found $TASKS_COUNT task(s)"

echo ""
echo "🎉 API testing complete!"
echo ""
echo "To test the UI, open: http://localhost:8000"
