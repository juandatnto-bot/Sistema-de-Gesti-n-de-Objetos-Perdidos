// Cliente mínimo del backend FastAPI.
// Por defecto usa /api, que Vite reenvía al backend (ver vite.config.ts).
const BASE = import.meta.env.VITE_API_URL ?? "/api";

async function pedir<T>(ruta: string, metodo = "GET", cuerpo?: unknown): Promise<T> {
  const res = await fetch(BASE + ruta, {
    method: metodo,
    headers: cuerpo ? { "Content-Type": "application/json" } : undefined,
    body: cuerpo ? JSON.stringify(cuerpo) : undefined,
  });
  const datos = await res.json().catch(() => null);
  if (!res.ok) {
    // La API devuelve { detail: "RN-xx: ..." } o la lista de errores de validación.
    const detalle = datos?.detail;
    const mensaje = Array.isArray(detalle)
      ? detalle.map((d: { msg: string }) => d.msg).join("; ")
      : (detalle ?? `Error ${res.status}`);
    throw new Error(mensaje);
  }
  return datos as T;
}

export const api = {
  get: <T>(ruta: string) => pedir<T>(ruta),
  post: <T>(ruta: string, cuerpo: unknown) => pedir<T>(ruta, "POST", cuerpo),
  put: <T>(ruta: string, cuerpo: unknown) => pedir<T>(ruta, "PUT", cuerpo),
};

export function fechaLegible(iso: string | null): string {
  if (!iso) return "—";
  return new Date(iso).toLocaleString("es-CO", { dateStyle: "medium", timeStyle: "short" });
}
