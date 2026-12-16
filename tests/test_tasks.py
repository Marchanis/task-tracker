def create_user_and_get_token(client, username, email):
    password = "TestPassword123!"

    register_response = client.post(
        "/auth/register",
        json={
            "username": username,
            "email": email,
            "password": password,
        },
    )
    assert register_response.status_code == 201

    login_response = client.post(
        "/auth/login",
        data={
            "username": email,
            "password": password,
        },
    )
    assert login_response.status_code == 200

    return login_response.json()["access_token"]


def test_create_task(client):
    token = create_user_and_get_token(
        client, "alice", "alice@example.com"
    )

    response = client.post(
        "/tasks/",
        json={
            "title": "Learn Docker",
            "description": "Practice Docker Compose",
            "due_date": "2026-12-31",
        },
        headers={"Authorization": f"Bearer {token}"},
    )

    assert response.status_code == 201
    data = response.json()
    assert data["title"] == "Learn Docker"
    assert data["description"] == "Practice Docker Compose"
    assert data["due_date"] == "2026-12-31"
    assert data["is_completed"] is False
    assert "id" in data


def test_list_tasks(client):
    token = create_user_and_get_token(
        client, "alice", "alice@example.com"
    )

    client.post(
        "/tasks/",
        json={"title": "First task"},
        headers={"Authorization": f"Bearer {token}"},
    )

    response = client.get(
        "/tasks/",
        headers={"Authorization": f"Bearer {token}"},
    )

    assert response.status_code == 200
    tasks = response.json()
    assert len(tasks) == 1
    assert tasks[0]["title"] == "First task"


def test_get_task(client):
    token = create_user_and_get_token(
        client, "alice", "alice@example.com"
    )
    headers = {"Authorization": f"Bearer {token}"}

    create_response = client.post(
        "/tasks/",
        json={"title": "Retrieve this task"},
        headers=headers,
    )
    task_id = create_response.json()["id"]

    response = client.get(f"/tasks/{task_id}", headers=headers)

    assert response.status_code == 200
    assert response.json()["id"] == task_id


def test_update_task(client):
    token = create_user_and_get_token(
        client, "alice", "alice@example.com"
    )
    headers = {"Authorization": f"Bearer {token}"}

    create_response = client.post(
        "/tasks/",
        json={"title": "Original title"},
        headers=headers,
    )
    task_id = create_response.json()["id"]

    response = client.patch(
        f"/tasks/{task_id}",
        json={
            "title": "Updated title",
            "is_completed": True,
        },
        headers=headers,
    )

    assert response.status_code == 200
    assert response.json()["title"] == "Updated title"
    assert response.json()["is_completed"] is True


def test_delete_task(client):
    token = create_user_and_get_token(
        client, "alice", "alice@example.com"
    )
    headers = {"Authorization": f"Bearer {token}"}

    create_response = client.post(
        "/tasks/",
        json={"title": "Delete this task"},
        headers=headers,
    )
    task_id = create_response.json()["id"]

    delete_response = client.delete(
        f"/tasks/{task_id}",
        headers=headers,
    )

    assert delete_response.status_code in (200, 204)

    get_response = client.get(
        f"/tasks/{task_id}",
        headers=headers,
    )
    assert get_response.status_code == 404


def test_user_cannot_access_another_users_task(client):
    alice_token = create_user_and_get_token(
        client, "alice", "alice@example.com"
    )
    bob_token = create_user_and_get_token(
        client, "bob", "bob@example.com"
    )

    create_response = client.post(
        "/tasks/",
        json={"title": "Alice's private task"},
        headers={"Authorization": f"Bearer {alice_token}"},
    )
    task_id = create_response.json()["id"]

    response = client.get(
        f"/tasks/{task_id}",
        headers={"Authorization": f"Bearer {bob_token}"},
    )

    assert response.status_code == 404


def test_update_task_rejects_null_title(client):
    token = create_user_and_get_token(
        client, "alice", "alice@example.com"
    )
    headers = {"Authorization": f"Bearer {token}"}

    create_response = client.post(
        "/tasks/",
        json={"title": "Keep this title"},
        headers=headers,
    )
    task_id = create_response.json()["id"]

    response = client.patch(
        f"/tasks/{task_id}",
        json={"title": None},
        headers=headers,
    )

    assert response.status_code == 422


def test_unauthenticated_user_cannot_list_tasks(client):
    response = client.get("/tasks/")

    assert response.status_code == 401


def test_user_cannot_update_another_users_task(client):
    alice_token = create_user_and_get_token(
        client, "alice", "alice@example.com"
    )
    bob_token = create_user_and_get_token(
        client, "bob", "bob@example.com"
    )

    create_response = client.post(
        "/tasks/",
        json={"title": "Alice's private task"},
        headers={"Authorization": f"Bearer {alice_token}"},
    )
    task_id = create_response.json()["id"]

    response = client.patch(
        f"/tasks/{task_id}",
        json={"title": "Bob changed this"},
        headers={"Authorization": f"Bearer {bob_token}"},
    )

    assert response.status_code == 404


def test_user_cannot_delete_another_users_task(client):
    alice_token = create_user_and_get_token(
        client, "alice", "alice@example.com"
    )
    bob_token = create_user_and_get_token(
        client, "bob", "bob@example.com"
    )

    create_response = client.post(
        "/tasks/",
        json={"title": "Alice's private task"},
        headers={"Authorization": f"Bearer {alice_token}"},
    )
    task_id = create_response.json()["id"]

    response = client.delete(
        f"/tasks/{task_id}",
        headers={"Authorization": f"Bearer {bob_token}"},
    )

    assert response.status_code == 404


def test_update_task_due_date(client):
    token = create_user_and_get_token(
        client, "alice", "alice@example.com"
    )
    headers = {"Authorization": f"Bearer {token}"}

    create_response = client.post(
        "/tasks/",
        json={"title": "Finish project"},
        headers=headers,
    )
    task_id = create_response.json()["id"]

    response = client.patch(
        f"/tasks/{task_id}",
        json={"due_date": "2026-12-31"},
        headers=headers,
    )

    assert response.status_code == 200
    assert response.json()["due_date"] == "2026-12-31"


def test_user_cannot_see_another_users_tasks_in_list(client):
    alice_token = create_user_and_get_token(
        client, "alice", "alice@example.com"
    )
    bob_token = create_user_and_get_token(
        client, "bob", "bob@example.com"
    )

    alice_headers = {"Authorization": f"Bearer {alice_token}"}
    bob_headers = {"Authorization": f"Bearer {bob_token}"}

    client.post(
        "/tasks/",
        json={"title": "Alice's private task"},
        headers=alice_headers,
    )

    client.post(
        "/tasks/",
        json={"title": "Bob's own task"},
        headers=bob_headers,
    )

    response = client.get("/tasks/", headers=bob_headers)

    assert response.status_code == 200

    tasks = response.json()
    assert len(tasks) == 1
    assert tasks[0]["title"] == "Bob's own task"
    assert all(task["title"] != "Alice's private task" for task in tasks)
def test_list_tasks_pagination(client):
    token = create_user_and_get_token(
        client, "alice", "alice@example.com"
    )
    headers = {"Authorization": f"Bearer {token}"}

    for number in range(5):
        response = client.post(
            "/tasks/",
            json={"title": f"Task {number}"},
            headers=headers,
        )
        assert response.status_code == 201

    first_page = client.get(
        "/tasks/?skip=0&limit=2",
        headers=headers,
    )
    second_page = client.get(
        "/tasks/?skip=2&limit=2",
        headers=headers,
    )

    assert first_page.status_code == 200
    assert second_page.status_code == 200
    assert len(first_page.json()) == 2
    assert len(second_page.json()) == 2

    first_ids = {task["id"] for task in first_page.json()}
    second_ids = {task["id"] for task in second_page.json()}

    assert first_ids.isdisjoint(second_ids)


def test_list_tasks_rejects_invalid_pagination(client):
    token = create_user_and_get_token(
        client, "alice", "alice@example.com"
    )
    headers = {"Authorization": f"Bearer {token}"}

    invalid_limit = client.get(
        "/tasks/?limit=101",
        headers=headers,
    )
    negative_skip = client.get(
        "/tasks/?skip=-1",
        headers=headers,
    )

    assert invalid_limit.status_code == 422
    assert negative_skip.status_code == 422