import { useCallback, useState } from "react";
import AuthForm from "./components/AuthForm.jsx";
import Dashboard from "./components/Dashboard.jsx";

const TOKEN_KEY = "task_tracker_token";

// localStorage can be blocked by browser settings, so never let it crash the app.
function readToken() {
  try {
    return localStorage.getItem(TOKEN_KEY);
  } catch {
    return null;
  }
}

function saveToken(token) {
  try {
    if (token) localStorage.setItem(TOKEN_KEY, token);
    else localStorage.removeItem(TOKEN_KEY);
  } catch {
    // ignore
  }
}

export default function App() {
  const [token, setToken] = useState(readToken);
  const [notice, setNotice] = useState("");

  const handleLogin = useCallback((newToken) => {
    saveToken(newToken);
    setToken(newToken);
    setNotice("");
  }, []);

  // useCallback keeps the same function between renders, so the dashboard
  // does not reload its tasks every time this component re-renders.
  const handleLogout = useCallback((message = "") => {
    saveToken(null);
    setToken(null);
    setNotice(message);
  }, []);

  if (token) {
    return <Dashboard token={token} onLogout={handleLogout} />;
  }
  return <AuthForm onLogin={handleLogin} notice={notice} />;
}
