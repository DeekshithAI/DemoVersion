# Backend Services

This folder contains all backend services for the Farm AI Assistant application.

## Structure

### 1. **sideview/**

- ML model for side-view crop analysis
- Disease detection and recommendations
- Port: 8001

### 2. **topview/**

- Top-view crop analysis (Coming Soon)
- Port: 8002 (reserved)

### 3. **sarvam-ai/**

- Sarvam AI chatbot service
- Natural language processing for agricultural queries
- Port: 8000

## Running Services

### Start All Services

```bash
python start_backend.py
```

### Start Individual Services

```bash
# Sarvam AI Chatbot
cd sarvam-ai
python main.py

# Side View Analysis
cd sideview
python main.py
```

## Requirements

- Python 3.8+
- See individual requirements.txt in each service folder
