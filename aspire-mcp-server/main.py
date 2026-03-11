"""
Aspire MCP Server - Main Application

Provides MCP (Model Context Protocol) tools for interacting with the Aspire Field Management API.
Implements secure credential resolution and API interaction patterns.
"""

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
import logging

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Initialize FastAPI app
app = FastAPI(
    title="Aspire MCP Server",
    description="MCP tools for Aspire Field Management API integration",
    version="1.0.0"
)

# Add CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/health")
async def health_check():
    """Health check endpoint."""
    return {
        "status": "healthy",
        "service": "aspire-mcp-server",
        "version": "1.0.0"
    }

@app.get("/")
async def root():
    """Root endpoint with service information."""
    return {
        "service": "Aspire MCP Server",
        "version": "1.0.0",
        "description": "MCP tools for Aspire Field Management API",
        "endpoints": {
            "health": "/health",
            "mcp": "/mcp"
        }
    }

# TODO: Implement MCP server endpoints and tools
# This will be completed in Phase 1.2 implementation

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8002)