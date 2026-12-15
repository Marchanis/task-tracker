import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

// In development the browser talks to Vite, and Vite forwards /api/* to the
// FastAPI server. This avoids CORS problems. In Docker, nginx does the same job.
const apiProxy = {
  "/api": {
    target: process.env.API_URL || "http://localhost:8000",
    changeOrigin: true,
    rewrite: (path) => path.replace(/^\/api/, ""),
  },
};

export default defineConfig({
  plugins: [react()],
  server: { port: 5173, proxy: apiProxy },
  preview: { port: 4173, proxy: apiProxy },
});
