// Every call goes to /api/... In development Vite forwards it to FastAPI,
// and in Docker nginx forwards it. The "/api" prefix is removed on the way.
const BASE = "/api";

export class ApiError extends Error {
  constructor(message, status) {
    super(message);
    this.status = status;
  }
}

// FastAPI sends errors as {"detail": "text"} or, for validation errors,
// {"detail": [{"loc": [...], "msg": "..."}]}. Turn both into one readable line.
function messageFrom(data, fallback) {
  const detail = data && data.detail;
  if (typeof detail === "string") return detail;
  if (Array.isArray(detail)) {
    return detail
      .map((e) => `${(e.loc || []).slice(1).join(".") || "field"}: ${e.msg}`)
      .join("; ");
  }
  return fallback;
}

async function request(path, { method = "GET", token, json, form } = {}) {
  const headers = {};
  let body;

  if (json !== undefined) {
    headers["Content-Type"] = "application/json";
    body = JSON.stringify(json);
  }
  if (form) {
    // The login endpoint expects form fields, not JSON.
    body = new URLSearchParams(form);
  }
  if (token) {
    headers.Authorization = `Bearer ${token}`;
  }

  let response;
  try {
    response = await fetch(`${BASE}${path}`, { method, headers, body });
  } catch {
    throw new ApiError("Cannot reach the server. Is the API running?", 0);
  }

  if (response.status === 204) return null;

  let data = null;
  try {
    data = await response.json();
  } catch {
    // not JSON, keep data as null
  }

  if (!response.ok) {
    throw new ApiError(
      messageFrom(data, `Request failed (${response.status})`),
      response.status
    );
  }
  return data;
}

export const register = (username, email, password) =>
  request("/auth/register", {
    method: "POST",
    json: { username, email, password },
  });

// FastAPI's login form calls the email field "username".
export const login = (email, password) =>
  request("/auth/login", {
    method: "POST",
    form: { username: email, password },
  });

// Trailing slashes matter: FastAPI redirects "/tasks" to "/tasks/".
export const listTasks = (token) => request("/tasks/", { token });

export const createTask = (token, task) =>
  request("/tasks/", { method: "POST", token, json: task });

export const updateTask = (token, id, changes) =>
  request(`/tasks/${id}`, { method: "PATCH", token, json: changes });

export const deleteTask = (token, id) =>
  request(`/tasks/${id}`, { method: "DELETE", token });
