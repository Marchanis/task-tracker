
import { useCallback, useEffect, useMemo, useState } from "react";
import {
  ApiError,
  createTask,
  deleteTask,
  listTasks,
  updateTask,
} from "../api.js";
import TaskItem from "./TaskItem.jsx";

const FILTERS = [
  { key: "all", label: "All" },
  { key: "active", label: "Active" },
  { key: "done", label: "Completed" },
];

export default function Dashboard({ token, onLogout }) {
  const [tasks, setTasks] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [filter, setFilter] = useState("all");
  const [search, setSearch] = useState("");
  const [busyId, setBusyId] = useState(null);
  const [adding, setAdding] = useState(false);
  const [newTitle, setNewTitle] = useState("");
  const [newDescription, setNewDescription] = useState("");
  const [newDueDate, setNewDueDate] = useState("");

  // Run an API action. A 401 means the token expired, so go back to login.
  const guard = useCallback(
    async (action) => {
      try {
        return await action();
      } catch (err) {
        if (err instanceof ApiError && err.status === 401) {
          onLogout("Your session expired. Please log in again.");
        } else {
          setError(err.message);
        }
        return undefined;
      }
    },
    [onLogout]
  );

  useEffect(() => {
    let cancelled = false;
    (async () => {
      const data = await guard(() => listTasks(token));
      if (!cancelled) {
        if (data) setTasks(data);
        setLoading(false);
      }
    })();
    return () => {
      cancelled = true;
    };
  }, [token, guard]);

  async function handleAdd(event) {
    event.preventDefault();
    const title = newTitle.trim();
    if (!title) return;

    setError("");
    setAdding(true);

    const created = await guard(() =>
      createTask(token, {
        title,
        description: newDescription.trim() || null,
        due_date: newDueDate || null,
      })
    );

    setAdding(false);

    if (created) {
      setTasks((current) => [created, ...current]);
      setNewTitle("");
      setNewDescription("");
      setNewDueDate("");
    }
  }

  async function changeTask(id, changes) {
    setError("");
    setBusyId(id);
    const updated = await guard(() => updateTask(token, id, changes));
    setBusyId(null);

    if (updated) {
      setTasks((current) => current.map((t) => (t.id === id ? updated : t)));
      return true;
    }
    return false;
  }

  const handleToggle = (task) =>
    changeTask(task.id, { is_completed: !task.is_completed });

  async function handleDelete(task) {
    if (!window.confirm(`Delete "${task.title}"? This cannot be undone.`)) return;

    setError("");
    setBusyId(task.id);
    const result = await guard(async () => {
      await deleteTask(token, task.id);
      return true;
    });
    setBusyId(null);

    if (result) {
      setTasks((current) => current.filter((t) => t.id !== task.id));
    }
  }

  const counts = useMemo(() => {
    const done = tasks.filter((t) => t.is_completed).length;
    return { all: tasks.length, done, active: tasks.length - done };
  }, [tasks]);

  const visible = useMemo(() => {
    const query = search.trim().toLowerCase();
    const filtered = tasks.filter((t) => {
      const matchesFilter =
        filter === "active" ? !t.is_completed :
        filter === "done" ? t.is_completed : true;
      const matchesSearch =
        !query ||
        t.title.toLowerCase().includes(query) ||
        (t.description || "").toLowerCase().includes(query);
      return matchesFilter && matchesSearch;
    });

    // newest first
    return [...filtered].sort(
      (a, b) => new Date(b.created_at) - new Date(a.created_at)
    );
  }, [tasks, filter, search]);

  const emptyText = {
    all: "No tasks yet. Add your first one above.",
    active: "Nothing left to do. Nice work.",
    done: "No completed tasks yet.",
  }[filter];

  return (
    <div className="dashboard">
      <header className="topbar">
        <div className="brand">
          <span className="brand-mark" aria-hidden="true">
            ✓
          </span>
          <h1>Task Tracker</h1>
        </div>
        <button type="button" className="btn" onClick={() => onLogout()}>
          Log out
        </button>
      </header>

      <main className="content">
        <section className="card">
          <h2>New task</h2>
          <form onSubmit={handleAdd} className="add-form">
            <label>
              Title
              <input
                type="text"
                value={newTitle}
                onChange={(e) => setNewTitle(e.target.value)}
                maxLength={255}
                placeholder="What needs to be done?"
                required
              />
            </label>

            <label>
              <span>
                Description <span className="hint">(optional)</span>
              </span>
              <textarea
                value={newDescription}
                onChange={(e) => setNewDescription(e.target.value)}
                rows={2}
              />
            </label>

            <label>
              Due date <span className="hint">(optional)</span>
              <input
                type="date"
                value={newDueDate}
                onChange={(e) => setNewDueDate(e.target.value)}
              />
            </label>

            <button
              type="submit"
              className="btn primary"
              disabled={adding || !newTitle.trim()}
            >
              {adding ? "Adding..." : "Add task"}
            </button>
          </form>
        </section>

        <section className="card">
          <div className="list-head">
            <h2>My tasks</h2>
            <p className="muted">
              {counts.active} active, {counts.done} completed
            </p>
          </div>

          <div
            className="progress-wrap"
            aria-label={`${counts.done} of ${counts.all} tasks completed`}
          >
            <div className="progress-label">
              <span>Completion progress</span>
              <strong>
                {counts.all
                  ? Math.round((counts.done / counts.all) * 100)
                  : 0}
                %
              </strong>
            </div>
            <div className="progress-track">
              <div
                className="progress-fill"
                style={{
                  width: `${
                    counts.all ? (counts.done / counts.all) * 100 : 0
                  }%`,
                }}
              />
            </div>
          </div>

          <label className="search-label">
            <span className="sr-only">Search tasks</span>
            <input
              type="search"
              value={search}
              onChange={(event) => setSearch(event.target.value)}
              placeholder="Search by task title or description..."
              aria-label="Search tasks"
            />
          </label>

          <div className="filters" role="group" aria-label="Filter tasks">
            {FILTERS.map(({ key, label }) => (
              <button
                key={key}
                type="button"
                className={`chip ${filter === key ? "selected" : ""}`}
                aria-pressed={filter === key}
                onClick={() => setFilter(key)}
              >
                {label} <span className="count">{counts[key]}</span>
              </button>
            ))}
          </div>

          {error && (
            <p className="banner error" role="alert">
              {error}
            </p>
          )}

          {loading ? (
            <p className="muted">Loading tasks...</p>
          ) : visible.length === 0 ? (
            <p className="empty">{emptyText}</p>
          ) : (
            <ul className="task-list">
              {visible.map((task) => (
                <TaskItem
                  key={task.id}
                  task={task}
                  busy={busyId === task.id}
                  onToggle={handleToggle}
                  onSave={changeTask}
                  onDelete={handleDelete}
                />
              ))}
            </ul>
          )}
        </section>
      </main>
    </div>
  );
}
