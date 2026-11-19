import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

export default defineConfig({
  plugins: [react()],
  server: {
    port: 5173,
    // Permite abrir la página a través de un túnel de VS Code (Port Forwarding).
    allowedHosts: [".devtunnels.ms"],
    // Las llamadas a /api se reenvían al backend FastAPI local. Así la página y
    // la API comparten un mismo origen y basta con compartir el puerto 5173.
    proxy: {
      "/api": {
        target: "http://127.0.0.1:8000",
        changeOrigin: true,
        rewrite: (ruta) => ruta.replace(/^\/api/, ""),
      },
    },
  },
});
