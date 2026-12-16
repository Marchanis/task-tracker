import os
import sys
from pathlib import Path

import pytest
from alembic.config import Config
from dotenv import load_dotenv
from fastapi.testclient import TestClient
from sqlalchemy.orm import sessionmaker

from alembic import command

PROJECT_ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(PROJECT_ROOT))

# Load credentials from the project .env file.
load_dotenv(PROJECT_ROOT / ".env")

# Explicitly target the isolated test database.
os.environ["DB_USER"] = os.getenv("POSTGRES_USER", "")
os.environ["DB_PASSWORD"] = os.getenv("POSTGRES_PASSWORD", "")
os.environ["DB_HOST"] = os.getenv("TEST_DB_HOST", "127.0.0.1")
os.environ["DB_PORT"] = os.getenv("TEST_DB_PORT", "5433")
os.environ["DB_NAME"] = os.getenv("TEST_DB_NAME", "task_tracker_test")

# The application requires this when security.py is imported.
if not os.getenv("JWT_SECRET_KEY"):
    raise RuntimeError("JWT_SECRET_KEY is missing from the environment")

# Import the application only after configuring its environment.
from app.database import engine, get_db
from app.main import app


@pytest.fixture(scope="session", autouse=True)
def apply_migrations():
    """Apply Alembic migrations to the test database once per test run."""
    config = Config(str(PROJECT_ROOT / "alembic.ini"))
    config.set_main_option(
        "script_location",
        str(PROJECT_ROOT / "alembic"),
    )

    command.upgrade(config, "head")


@pytest.fixture
def db_session():
    """Give each test an isolated transaction."""
    connection = engine.connect()
    transaction = connection.begin()

    TestingSessionLocal = sessionmaker(
        bind=connection,
        autoflush=False,
        autocommit=False,
        join_transaction_mode="create_savepoint",
    )

    db = TestingSessionLocal()

    try:
        yield db
    finally:
        db.close()
        transaction.rollback()
        connection.close()


@pytest.fixture
def client(db_session):
    """Provide an HTTP client using the test database."""

    def override_get_db():
        yield db_session

    app.dependency_overrides[get_db] = override_get_db

    try:
        with TestClient(app) as test_client:
            yield test_client
    finally:
        app.dependency_overrides.clear()
