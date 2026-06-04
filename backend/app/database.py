from contextlib import asynccontextmanager
from app.config import settings

# Try to import SQLAlchemy async engine; if unavailable, provide a lightweight
# fallback so the FastAPI app can run in environments without full DB deps.
try:
    from sqlalchemy.ext.asyncio import create_async_engine, AsyncSession, async_sessionmaker
    from sqlalchemy.orm import declarative_base

    # Convert PostgreSQL URL to async version
    DATABASE_URL = settings.DATABASE_URL.replace("postgresql://", "postgresql+asyncpg://")

    # Create async engine
    engine = create_async_engine(
        DATABASE_URL,
        echo=settings.DEBUG,
        pool_size=settings.DATABASE_POOL_SIZE,
        max_overflow=settings.DATABASE_MAX_OVERFLOW,
        pool_pre_ping=True,
    )

    # Create async session factory
    AsyncSessionLocal = async_sessionmaker(
        engine,
        class_=AsyncSession,
        expire_on_commit=False,
        autocommit=False,
        autoflush=False,
    )

    # Base class for models
    Base = declarative_base()

    async def get_db():
        """Dependency for getting database session"""
        async with AsyncSessionLocal() as session:
            try:
                yield session
                await session.commit()
            except Exception:
                await session.rollback()
                raise
            finally:
                await session.close()

except Exception:
    # Lightweight dummy engine and session to allow the app to start when
    # SQLAlchemy/asyncpg/psycopg2 are not installed (development machines).
    class _DummyConn:
        async def run_sync(self, fn, *args, **kwargs):
            return None

    class _DummyBegin:
        async def __aenter__(self):
            return _DummyConn()

        async def __aexit__(self, exc_type, exc, tb):
            return False

    class _DummyEngine:
        def __init__(self):
            self.dummy = True

        def begin(self):
            return _DummyBegin()

    engine = _DummyEngine()
    Base = object()

    @asynccontextmanager
    async def get_db():
        # Provide a dummy DB dependency that yields None
        try:
            yield None
        finally:
            return

    AsyncSessionLocal = None
