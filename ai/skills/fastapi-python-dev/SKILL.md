---
name: fastapi-python-dev
description: Modern Python 3.12+ and FastAPI development guide focusing on Pydantic v2 schemas, async patterns, dependency injection, and lean architecture.
---

# FastAPI & Modern Python Development

Production guide for building high-performance, maintainable APIs using FastAPI and Python 3.12+.

## 1. Core Principles (Ponytail Senior Dev Mode)

1. **Native Features Over Dependencies**: Use Python 3.12 standard library features (`typing`, `dataclasses`, `pathlib`, `asyncio`) before adding external packages.
2. **Lean Dependency Footprint**: Avoid monolithic libraries when lightweight alternatives exist (e.g. `httpx` instead of `requests`).
3. **Formatters**: Strictly follow `ruff check` and `ruff format` (or `black`).

## 2. Pydantic v2 Schema Design

- Use `model_config = ConfigDict(from_attributes=True, strict=True)`.
- Use `Annotated` for reusable field validation:
  ```python
  from typing import Annotated
  from pydantic import BaseModel, Field, EmailStr

  class UserCreate(BaseModel):
      email: EmailStr
      username: Annotated[str, Field(min_length=3, max_length=50, pattern=r"^[a-zA-Z0-9_-]+$")]
  ```

## 3. Dependency Injection & Resource Lifespans

- Use `@asynccontextmanager` on the FastAPI app lifespan for database pools and external connections:
  ```python
  @asynccontextmanager
  async def lifespan(app: FastAPI):
      # Startup: initialize connection pools
      await db.connect()
      yield
      # Shutdown: close resources cleanly
      await db.disconnect()
  ```
- Use `Depends()` for service resolution, request scoping, and auth token validation.

## 4. Async Best Practices

- Never run blocking I/O (synchronous file reads, `time.sleep`, heavy CPU compute) inside `async def` routes. Use `asyncio.to_thread()` if blocking legacy calls are unavoidable.
- Use `async with httpx.AsyncClient()` for outgoing HTTP requests.
