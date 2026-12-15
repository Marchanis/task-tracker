import { useState } from "react";

function formatDate(value) {
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return "";
  return date.toLocaleDateString(undefined, {
    month: "short",
    day: "numeric",
    year: "numeric",
  });
}

export default function TaskItem({ task, busy, onToggle, onSave, onDelete }) {
  const [editing, setEditing] = useState(false);
  const [title, setTitle] = useState(task.title);
  const [description, setDescription] = useState(task.description || "");

  function startEdit() {
    setTitle(task.title);
    setDescription(task.description || "");
    setEditing(true);
  }

  async function handleSave(event) {
    event.preventDefault();
    const cleanTitle = title.trim();
    if (!cleanTitle) return;

    const ok = await onSave(task.id, {
      title: cleanTitle,
      description: description.trim() || null,
    });
    if (ok) setEditing(false);
  }

  if (editing) {
    return (
      <li className="task editing">
        <form onSubmit={handleSave} className="edit-form">
          <label>
            Title
            <input
              type="text"
              value={title}
              onChange={(e) => setTitle(e.target.value)}
              maxLength={255}
              required
              autoFocus
            />
          </label>
          <label>
            Description
            <textarea
              value={description}
              onChange={(e) => setDescription(e.target.value)}
              rows={3}
            />
          </label>
          <div className="row">
            <button type="submit" className="btn primary" disabled={busy || !title.trim()}>
              Save
            </button>
            <button type="button" className="btn" onClick={() => setEditing(false)} disabled={busy}>
              Cancel
            </button>
          </div>
        </form>
      </li>
    );
  }

  return (
    <li className={`task ${task.is_completed ? "done" : ""}`}>
      <input
        type="checkbox"
        className="check"
        checked={task.is_completed}
        onChange={() => onToggle(task)}
        disabled={busy}
        aria-label={
          task.is_completed
            ? `Mark "${task.title}" as not done`
            : `Mark "${task.title}" as done`
        }
      />

      <div className="task-body">
        <p className="task-title">{task.title}</p>
        {task.description && <p className="task-desc">{task.description}</p>}
        <p className="task-meta">Created {formatDate(task.created_at)}</p>
      </div>

      <div className="task-actions">
        <button type="button" className="btn small" onClick={startEdit} disabled={busy}>
          Edit
        </button>
        <button
          type="button"
          className="btn small danger"
          onClick={() => onDelete(task)}
          disabled={busy}
        >
          Delete
        </button>
      </div>
    </li>
  );
}
