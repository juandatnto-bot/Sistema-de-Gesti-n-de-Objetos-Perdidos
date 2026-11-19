// Pantalla 1 — Catálogo público con búsqueda.
// Muestra SOLO las columnas de la vista v_catalogo_publico (RN-30).
import { useEffect, useState } from "react";
import { api, fechaLegible } from "../api";
import type { CatalogoPublico, Lugar, TipoObjeto } from "../types";

interface Filtros {
  fecha_desde: string;
  fecha_hasta: string;
  tipo: string;
  texto: string;
  lugar: string;
  estado: string;
}

const VACIOS: Filtros = { fecha_desde: "", fecha_hasta: "", tipo: "", texto: "", lugar: "", estado: "" };

export default function Catalogo({ onReclamar }: { onReclamar: (o: CatalogoPublico) => void }) {
  const [filtros, setFiltros] = useState<Filtros>(VACIOS);
  const [objetos, setObjetos] = useState<CatalogoPublico[]>([]);
  const [tipos, setTipos] = useState<TipoObjeto[]>([]);
  const [lugares, setLugares] = useState<Lugar[]>([]);
  const [error, setError] = useState("");

  function buscar(f: Filtros) {
    const params = new URLSearchParams(Object.entries(f).filter(([, v]) => v !== ""));
    api
      .get<CatalogoPublico[]>(`/catalogo?${params}`)
      .then((filas) => {
        setObjetos(filas);
        setError("");
      })
      .catch((e: Error) => setError(e.message));
  }

  useEffect(() => {
    api.get<TipoObjeto[]>("/tipos").then(setTipos).catch(() => {});
    api.get<Lugar[]>("/lugares").then(setLugares).catch(() => {});
    buscar(VACIOS);
  }, []);

  const cambiar = (campo: keyof Filtros) => (e: { target: { value: string } }) =>
    setFiltros({ ...filtros, [campo]: e.target.value });

  return (
    <section>
      <h1>¿Perdiste algo en el campus?</h1>
      <p className="ayuda">
        Busca entre los objetos que están en custodia. Si reconoces el tuyo, preséntate como reclamante:
        te haremos unas preguntas que solo el dueño sabe responder.
      </p>

      <form
        className="filtros"
        onSubmit={(e) => {
          e.preventDefault();
          buscar(filtros);
        }}
      >
        <label>
          Encontrado desde
          <input type="date" value={filtros.fecha_desde} onChange={cambiar("fecha_desde")} />
        </label>
        <label>
          Hasta
          <input type="date" value={filtros.fecha_hasta} onChange={cambiar("fecha_hasta")} />
        </label>
        <label>
          Tipo
          <select value={filtros.tipo} onChange={cambiar("tipo")}>
            <option value="">Todos</option>
            {tipos.map((t) => (
              <option key={t.id_tipo} value={t.nombre}>
                {t.nombre}
              </option>
            ))}
          </select>
        </label>
        <label>
          Lugar
          <select value={filtros.lugar} onChange={cambiar("lugar")}>
            <option value="">Todos</option>
            {lugares.map((l) => (
              <option key={l.id_lugar} value={l.nombre}>
                {l.nombre} ({l.edificio})
              </option>
            ))}
          </select>
        </label>
        <label>
          Estado
          <select value={filtros.estado} onChange={cambiar("estado")}>
            <option value="">Todos</option>
            <option value="DISPONIBLE">Disponible</option>
            <option value="EN_VERIFICACION">En verificación</option>
          </select>
        </label>
        <label className="ancho">
          Descripción
          <input placeholder="Ej.: negro, celular, llaves…" value={filtros.texto} onChange={cambiar("texto")} />
        </label>
        <div className="acciones">
          <button type="submit">Buscar</button>
          <button
            type="button"
            className="secundario"
            onClick={() => {
              setFiltros(VACIOS);
              buscar(VACIOS);
            }}
          >
            Limpiar
          </button>
        </div>
      </form>

      {error && <p className="error">{error}</p>}
      <p className="ayuda">{objetos.length} objeto(s) encontrados</p>

      <div className="tarjetas">
        {objetos.map((o) => (
          <article key={o.id_objeto} className="tarjeta">
            <div className="foto" title={o.foto_url ?? "Sin fotografía"}>
              {o.foto_url ? "Fotografía" : "Sin fotografía"}
            </div>
            <div className="cuerpo">
              <span className={`estado ${o.estado}`}>
                {o.estado === "DISPONIBLE" ? "Disponible" : "En verificación"}
              </span>
              <h3>{o.descripcion_publica}</h3>
              <dl>
                <dt>Tipo</dt>
                <dd>{o.tipo}</dd>
                <dt>Encontrado</dt>
                <dd>{fechaLegible(o.fecha_hallazgo)}</dd>
                <dt>Lugar</dt>
                <dd>
                  {o.lugar} · {o.edificio}
                </dd>
              </dl>
              <button onClick={() => onReclamar(o)}>Es mío, quiero reclamarlo</button>
            </div>
          </article>
        ))}
      </div>
    </section>
  );
}
