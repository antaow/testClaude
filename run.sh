#!/bin/bash

# Create necessary directories
mkdir -p docs 

# Check if backend directory exists
if [ ! -d "backend" ]; then
    echo "Error: backend directory not found"
    exit 1
fi

echo "Starting Course Materials RAG System..."
echo "Make sure you have set your ANTHROPIC_API_KEY in .env"

# Set HuggingFace mirror for China users (optional)
# Comment out the next line if you don't need the mirror
export HF_ENDPOINT=https://hf-mirror.com

# Change to backend directory and start the server
cd backend && uv run uvicorn app:app --reload --port 8000