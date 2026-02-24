# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Retrieval-Augmented Generation (RAG) system for answering questions about course materials using semantic search and AI-powered responses. The application uses:
- **FastAPI** for the web server
- **ChromaDB** for vector storage
- **Anthropic Claude** for AI generation
- **Sentence Transformers** for embeddings

## Development Commands

**IMPORTANT: This project uses `uv` as the Python package manager. Always use `uv` to run commands - never use `pip` or `python` directly.**

### Prerequisites
- Python 3.13 or higher
- uv package manager (install with: `curl -LsSf https://astral.sh/uv/install.sh | sh`)

### Package Management

```bash
# Install dependencies (first time or when dependencies change)
uv sync

# Add a new dependency
uv add <package-name>

# Add a development dependency
uv add --dev <package-name>

# Run Python scripts/commands
uv run <script>
uv run python <script.py>
```

### Running the Application
```bash
# Quick start (recommended)
chmod +x run.sh
./run.sh

# Manual start
cd backend
uv run uvicorn app:app --reload --port 8000

# Run with different port
uv run uvicorn app:app --reload --port 8080
```

### Common Development Tasks

```bash
# Add a new Python dependency
uv add fastapi

# Run Python scripts directly
uv run python script.py

# Run tests (if test suite exists)
uv run pytest

# Start a Python REPL with dependencies loaded
uv run python
```

The application will be available at:
- Web Interface: `http://localhost:8000`
- API Documentation: `http://localhost:8000/docs`

### Environment Setup
Create a `.env` file in the root directory:
```
ANTHROPIC_API_KEY=your_anthropic_api_key_here

# Optional: For users in China, use HuggingFace mirror
HF_ENDPOINT=https://hf-mirror.com
```

## Architecture

### Core Components

**RAGSystem** (`backend/rag_system.py`) - Main orchestrator that coordinates all components:
- `add_course_document()` - Add a single course document
- `add_course_folder()` - Batch load from folder with duplicate detection
- `query()` - Process user queries using RAG pipeline with tool-based search

**VectorStore** (`backend/vector_store.py`) - ChromaDB wrapper with two collections:
- `course_catalog` - Stores course metadata (titles, instructors, links)
- `course_content` - Stores chunked course content for semantic search
- Key method: `search(query, course_name, lesson_number, limit)` - Unified search with automatic course name resolution

**DocumentProcessor** (`backend/document_processor.py`) - Parses course documents:
- Expects structured format: `Course Title:`, `Course Link:`, `Course Instructor:` followed by `Lesson N:` markers
- Chunks text with configurable overlap for context preservation
- First chunk of each lesson gets lesson context prefix

**AIGenerator** (`backend/ai_generator.py`) - Claude API wrapper:
- Uses tool calling for search operations
- Static system prompt for consistency
- Returns direct text responses

**Search Tools** (`backend/search_tools.py`) - Tool abstraction for AI:
- `Tool` abstract base class
- `CourseSearchTool` - Executes semantic search through VectorStore
- `ToolManager` - Registers tools and handles execution

**SessionManager** (`backend/session_manager.py`) - Conversation history:
- Tracks message exchanges per session
- Configurable history limit (default: 2 exchanges)

### Application Entry Point

**FastAPI App** (`backend/app.py`):
- `/api/query` - POST endpoint for queries (returns answer + sources + session_id)
- `/api/courses` - GET endpoint for course statistics
- Serves static frontend from `/frontend` directory
- Startup event loads documents from `../docs` folder

### Data Models (`backend/models.py`)

- `Course` - Course metadata with lessons list
- `Lesson` - Individual lesson with number, title, link
- `CourseChunk` - Text chunk with course/lesson metadata

### Configuration (`backend/config.py`)

Key settings (dataclass):
- `CHUNK_SIZE: 800` - Text chunk character limit
- `CHUNK_OVERLAP: 100` - Overlap between chunks
- `MAX_RESULTS: 5` - Search results limit
- `MAX_HISTORY: 2` - Conversation exchanges to remember
- `EMBEDDING_MODEL: "all-MiniLM-L6-v2"` - Sentence transformer model
- `CHROMA_PATH: "./chroma_db"` - Vector DB storage location

## Document Format

Course documents in `docs/` folder should follow this structure:
```
Course Title: [title]
Course Link: [url]
Course Instructor: [name]

Lesson 0: [lesson title]
Lesson Link: [url]
[lesson content...]

Lesson 1: [another lesson]
[lesson content...]
```

## Key Design Patterns

1. **Two-Collection Storage**: Course metadata and content are stored separately - metadata in `course_catalog` for course discovery, content chunks in `course_content` for semantic search

2. **Semantic Course Resolution**: The `VectorStore._resolve_course_name()` method uses vector search to match partial course names (e.g., "MCP" matches "Model Context Protocol Course")

3. **Tool-Based Search**: AI uses `CourseSearchTool` via Claude's tool calling API instead of direct retrieval - this gives the AI control over when to search

4. **Source Tracking**: Search tools maintain `last_sources` list that's exposed to the frontend for attribution

5. **Duplicate Prevention**: `add_course_folder()` checks existing course titles before processing to avoid re-adding documents
