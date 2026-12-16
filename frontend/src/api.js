const BASE = "/api";

export class ApiError extends Error {
  constructor(message, status) {
    super(message);
    this.status = status;
  }
}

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
    // Response was not JSON.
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

export const login = (email, password) =>
  request("/auth/login", {
    method: "POST",
    form: { username: email, password },
  });

// Fetch a paginated list of tasks.
export const listTasks = (token, { skip = 0, limit = 10 } = {}) => {
  const params = new URLSearchParams({
    skip: String(skip),
    limit: String(limit),
  });

  return request(`/tasks/?${params.toString()}`, { token });
};

export const createTask = (token, task) =>
  request("/tasks/", { method: "POST", token, json: task });

export const updateTask = (token, id, changes) =>
  request(`/tasks/${id}`, { method: "PATCH", token, json: changes });

export const deleteTask = (token, id) =>
  request(`/tasks/${id}`, { method: "DELETE", token });
