import { useState } from "react";
import { login, register } from "../api.js";

export default function AuthForm({ onLogin, notice }) {
  const [mode, setMode] = useState("login"); // "login" or "register"
  const [username, setUsername] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);

  const isRegister = mode === "register";

  function switchMode(next) {
    setMode(next);
    setError("");
  }

  async function handleSubmit(event) {
    event.preventDefault();
    setError("");

    // Same rules as the API, so the user gets feedback right away.
    if (isRegister && username.trim().length < 3) {
      setError("Username must be at least 3 characters.");
      return;
    }
    if (isRegister && password.length < 8) {
      setError("Password must be at least 8 characters.");
      return;
    }

    setLoading(true);
    try {
      if (isRegister) {
        await register(username.trim(), email.trim(), password);
      }
      const { access_token } = await login(email.trim(), password);
      onLogin(access_token);
    } catch (err) {
      setError(err.message);
      setLoading(false);
    }
  }

  return (
    <main className="auth-page">
      <section className="card auth-card">
        <div className="brand">
          <span className="brand-mark" aria-hidden="true">
            ✓
          </span>
          <h1>Task Tracker</h1>
        </div>
        <p className="muted">
          {isRegister
            ? "Create an account to start tracking your tasks."
            : "Log in to see your tasks."}
        </p>

        {notice && <p className="banner info" role="status">{notice}</p>}
        {error && <p className="banner error" role="alert">{error}</p>}

        <form onSubmit={handleSubmit} noValidate={false}>
          {isRegister && (
            <label>
              Username
              <input
                type="text"
                value={username}
                onChange={(e) => setUsername(e.target.value)}
                autoComplete="username"
                minLength={3}
                maxLength={100}
                required
              />
            </label>
          )}

          <label>
            Email
            <input
              type="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              autoComplete="email"
              required
            />
          </label>

          <label>
            Password
            <input
              type="password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              autoComplete={isRegister ? "new-password" : "current-password"}
              minLength={isRegister ? 8 : undefined}
              required
            />
            {isRegister && <span className="hint">At least 8 characters.</span>}
          </label>

          <button type="submit" className="btn primary full" disabled={loading}>
            {loading ? "Please wait..." : isRegister ? "Create account" : "Log in"}
          </button>
        </form>

        <p className="switch">
          {isRegister ? "Already have an account? " : "New here? "}
          <button
            type="button"
            className="link"
            onClick={() => switchMode(isRegister ? "login" : "register")}
          >
            {isRegister ? "Log in" : "Create an account"}
          </button>
        </p>
      </section>
    </main>
  );
}
