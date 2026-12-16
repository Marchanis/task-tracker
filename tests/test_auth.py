from datetime import UTC, datetime, timedelta

import jwt

from app.security import ALGORITHM, SECRET_KEY


def test_register_user(client):
    response = client.post(
        "/auth/register",
        json={
            "username": "testuser",
            "email": "testuser@example.com",
            "password": "TestPassword123!",
        },
    )

    assert response.status_code == 201
    data = response.json()
    assert data["username"] == "testuser"
    assert data["email"] == "testuser@example.com"
    assert "hashed_password" not in data


def test_register_duplicate_email(client):
    payload = {
        "username": "testuser",
        "email": "testuser@example.com",
        "password": "TestPassword123!",
    }

    first_response = client.post("/auth/register", json=payload)
    second_response = client.post("/auth/register", json=payload)

    assert first_response.status_code == 201
    assert second_response.status_code == 409


def test_login_success(client):
    client.post(
        "/auth/register",
        json={
            "username": "testuser",
            "email": "testuser@example.com",
            "password": "TestPassword123!",
        },
    )

    response = client.post(
        "/auth/login",
        data={
            "username": "testuser@example.com",
            "password": "TestPassword123!",
        },
    )

    assert response.status_code == 200
    data = response.json()
    assert "access_token" in data
    assert data["token_type"] == "bearer"


def test_login_wrong_password(client):
    client.post(
        "/auth/register",
        json={
            "username": "testuser",
            "email": "testuser@example.com",
            "password": "TestPassword123!",
        },
    )

    response = client.post(
        "/auth/login",
        data={
            "username": "testuser@example.com",
            "password": "WrongPassword123!",
        },
    )

    assert response.status_code == 401


def test_invalid_jwt_token(client):
    response = client.get(
        "/tasks/",
        headers={"Authorization": "Bearer invalid-token"},
    )

    assert response.status_code == 401

def test_expired_jwt_token(client):
    expired_token = jwt.encode(
        {
            "sub": "00000000-0000-0000-0000-000000000001",
            "exp": datetime.now(UTC) - timedelta(minutes=1),
        },
        SECRET_KEY,
        algorithm=ALGORITHM,
    )

    response = client.get(
        "/tasks/",
        headers={"Authorization": f"Bearer {expired_token}"},
    )

    assert response.status_code == 401
    
from app.models import User
from app.security import create_access_token


def test_inactive_user_cannot_access_tasks(client, db_session):
    client.post(
        "/auth/register",
        json={
            "username": "inactiveuser",
            "email": "inactive@example.com",
            "password": "TestPassword123!",
        },
    )

    user = db_session.query(User).filter(
        User.email == "inactive@example.com"
    ).first()

    user.is_active = False
    db_session.commit()

    token = create_access_token(str(user.id))

    response = client.get(
        "/tasks/",
        headers={"Authorization": f"Bearer {token}"},
    )

    assert response.status_code == 403