import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import {
  ApiError,
  createTask,
  deleteTask,
  listTasks,
  updateTask,
} from "../api.js";
import TaskItem from "./TaskItem.jsx";

const PAGE_SIZE = 10;

const FILTERS = [
  { key: "all", label: "All" },
  { key: "active", label: "Active" },
  { key: "done", label: "Completed" },
];

export default function Dashboard({ token, onLogout }) {
  const [tasks, setTasks] = useState([]);
  const [loading, setLoading] = useState(true);
  const [loadingMore, setLoadingMore] = useState(false);
  const [hasMore, setHasMore] = useState(false);
  const [error, setError] = useState("");
  const [filter, setFilter] = useState("all");
  const [search, setSearch] = useState("");
  const [busyId, setBusyId] = useState(null);
  const [adding, setAdding] = useState(false);
  const [newTitle, setNewTitle] = useState("");
  const [newDescription, setNewDescription] = useState("");
  const [newDueDate, setNewDueDate] = useState("");

  // Invalidates an older pagination request after a refresh.
  const paginationRequestId = useRef(0);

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

  // Fetch the first page and reset the pagination window.
  const refreshTasks = useCallback(async () => {
    paginationRequestId.current += 1;
    setLoading(true);
    setError("");

    const data = await guard(() =>
      listTasks(token, { skip: 0, limit: PAGE_SIZE })
    );

    if (data) {
      setTasks(data);
      setHasMore(data.length === PAGE_SIZE);
    }

    setLoading(false);
  }, [guard, token]);

  useEffect(() => {
    let cancelled = false;

    async function loadInitialTasks() {
      const data = await guard(() =>
        listTasks(token, { skip: 0, limit: PAGE_SIZE })
      );

      if (cancelled) return;

      if (data) {
        setTasks(data);
        setHasMore(data.length === PAGE_SIZE);
      }

      setLoading(false);
    }

    loadInitialTasks();

    return () => {
      cancelled = true;
    };
  }, [token, guard]);

  // Load the next page without replacing existing tasks.
  async function handleLoadMore() {
    if (loading || loadingMore || !hasMore) return;

    const requestId = paginationRequestId.current;

    setError("");
    setLoadingMore(true);

    const data = await guard(() =>
      listTasks(token, {
        skip: tasks.length,
        limit: PAGE_SIZE,
      })
    );

    // Ignore results from a request started before a refresh.
    if (requestId === paginationRequestId.current && data) {
      setTasks((current) => [...current, ...data]);
      setHasMore(data.length === PAGE_SIZE);
    }

    setLoadingMore(false);
  }

  async function handleAdd(event) {
    event.preventDefault();

    const title = newTitle.trim();
    if (!title || adding) return;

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
      setNewTitle("");
      setNewDescription("");
      setNewDueDate("");

      // Refresh instead of inserting locally. This keeps the server
      // ordering and the next pagination offset consistent.
      await refreshTasks();
    }
  }

  async function changeTask(id, changes) {
    setError("");
    setBusyId(id);

    const updated = await guard(() => updateTask(token, id, changes));

    setBusyId(null);

    if (updated) {
      setTasks((current) =>
        current.map((task) => (task.id === id ? updated : task))
      );

      return true;
    }

    return false;
  }

  const handleToggle = (task) =>
    changeTask(task.id, { is_completed: !task.is_completed });

  async function handleDelete(task) {
    if (!window.confirm(`Delete "${task.title}"? This cannot be undone.`)) {
      return;
    }

    setError("");
    setBusyId(task.id);

    const result = await guard(async () => {
      await deleteTask(token, task.id);
      return true;
    });

    setBusyId(null);

    if (result) {
      // Refresh the first page so the next offset remains correct.
      await refreshTasks();
    }
  }

  const counts = useMemo(() => {
    const done = tasks.filter((task) => task.is_completed).length;

    return {
      all: tasks.length,
      done,
      active: tasks.length - done,
    };
  }, [tasks]);

  const visible = useMemo(() => {
    const query = search.trim().toLowerCase();

    const filtered = tasks.filter((task) => {
      const matchesFilter =
        filter === "active"
          ? !task.is_completed
          : filter === "done"
            ? task.is_completed
            : true;

      const matchesSearch =
        !query ||
        task.title.toLowerCase().includes(query) ||
        (task.description || "").toLowerCase().includes(query);

      return matchesFilter && matchesSearch;
    });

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
                onChange={(event) => setNewTitle(event.target.value)}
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
                onChange={(event) => setNewDescription(event.target.value)}
                rows={2}
              />
            </label>

            <label>
              Due date <span className="hint">(optional)</span>
              <input
                type="date"
                value={newDueDate}
                onChange={(event) => setNewDueDate(event.target.value)}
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
            aria-label={`${counts.done} of ${counts.all} loaded tasks completed`}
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

          <p className="muted">Showing {tasks.length} loaded tasks</p>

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
            <p className="empty">
              {hasMore
                ? "No matching tasks in the tasks loaded so far. Load more to search older tasks."
                : emptyText}
            </p>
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

          {!loading && hasMore && (
            <div className="load-more">
              <button
                type="button"
                className="btn"
                onClick={handleLoadMore}
                disabled={loadingMore}
              >
                {loadingMore ? "Loading..." : "Load more"}
              </button>
            </div>
          )}
        </section>
      </main>
    </div>
  );
}
