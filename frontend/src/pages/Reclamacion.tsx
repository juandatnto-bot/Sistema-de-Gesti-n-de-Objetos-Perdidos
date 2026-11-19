// Pantalla 2 — Formulario de reclamación con las preguntas de rasgos ocultos.
// El reclamante se identifica con su documento (RN-02) y responde cada pregunta;
// nunca ve las respuestas secretas.
import { useEffect, useState } from "react";
import { api, fechaLegible } from "../api";
import type { CatalogoPublico, Persona, PreguntaPublica } from "../types";

export default function Reclamacion({ objeto, onVolver }: { objeto: CatalogoPublico; onVolver: () => void }) {
  const [preguntas, setPreguntas] = useState<PreguntaPublica[]>([]);
  const [tipoDocumento, setTipoDocumento] = useState<Persona["tipo_documento"]>("CC");
  const [numeroDocumento, setNumeroDocumento] = useState("");
  const [informacion, setInformacion] = useState("");
  const [respuestas, setRespuestas] = useState<Record<number, string>>({});
  const [error, setError] = useState("");
  const [creada, setCreada] = useState<number | null>(null);
  const [enviando, setEnviando] = useState(false);

  useEffect(() => {
    api
      .get<PreguntaPublica[]>(`/catalogo/${objeto.id_objeto}/preguntas`)
      .then(setPreguntas)
      .catch((e: Error) => setError(e.message));
  }, [objeto.id_objeto]);

  async function enviar(e: React.FormEvent) {
    e.preventDefault();
    setError("");
    setEnviando(true);
    try {
      const r = await api.post<{ id_reclamacion: number }>("/reclamaciones", {
        id_objeto: objeto.id_objeto,
        tipo_documento: tipoDocumento,
        numero_documento: numeroDocumento.trim(),
        informacion_verificacion: informacion.trim(),
        respuestas: preguntas.map((p) => ({
          numero_rasgo: p.numero_rasgo,
          respuesta_dada: (respuestas[p.numero_rasgo] ?? "").trim(),
        })),
      });
      setCreada(r.id_reclamacion);
    } catch (err) {
      setError((err as Error).message);
    } finally {
      setEnviando(false);
    }
  }

  if (creada !== null) {
    return (
      <section className="panel-centro">
        <h1>Reclamación recibida</h1>
        <p>
          Tu reclamación quedó registrada con el número <strong>{creada}</strong>. Un funcionario revisará tus
          respuestas y te contactará al correo registrado. Lleva tu documento cuando vengas a recogerlo.
        </p>
        <button onClick={onVolver}>Volver al catálogo</button>
      </section>
    );
  }

  return (
    <section className="panel-centro">
      <button className="enlace" onClick={onVolver}>
        ← Volver al catálogo
      </button>
      <h1>Reclamar objeto #{objeto.id_objeto}</h1>
      <div className="resumen">
        <strong>{objeto.descripcion_publica}</strong>
        <span>
          {objeto.tipo} · encontrado el {fechaLegible(objeto.fecha_hallazgo)} en {objeto.lugar} ({objeto.edificio})
        </span>
      </div>

      <form onSubmit={enviar} className="formulario">
        <fieldset>
          <legend>¿Quién eres?</legend>
          <div className="fila">
            <label>
              Tipo de documento
              <select
                value={tipoDocumento}
                onChange={(e) => setTipoDocumento(e.target.value as Persona["tipo_documento"])}
              >
                <option value="CC">Cédula de ciudadanía</option>
                <option value="TI">Tarjeta de identidad</option>
                <option value="CE">Cédula de extranjería</option>
                <option value="PA">Pasaporte</option>
              </select>
            </label>
            <label>
              Número de documento
              <input required maxLength={20} value={numeroDocumento} onChange={(e) => setNumeroDocumento(e.target.value)} />
            </label>
          </div>
        </fieldset>

        <fieldset>
          <legend>Preguntas de verificación</legend>
          <p className="ayuda">Responde con lo que recuerdes del objeto. Solo el dueño debería saberlo.</p>
          {preguntas.map((p) => (
            <label key={p.numero_rasgo}>
              {p.numero_rasgo}. {p.pregunta}
              <input
                required
                maxLength={150}
                value={respuestas[p.numero_rasgo] ?? ""}
                onChange={(e) => setRespuestas({ ...respuestas, [p.numero_rasgo]: e.target.value })}
              />
            </label>
          ))}
        </fieldset>

        <fieldset>
          <legend>Información adicional</legend>
          <label>
            ¿Dónde y cuándo lo perdiste? ¿Algún otro detalle que pruebe que es tuyo?
            <textarea required rows={4} value={informacion} onChange={(e) => setInformacion(e.target.value)} />
          </label>
        </fieldset>

        {error && <p className="error">{error}</p>}
        <button type="submit" disabled={enviando || preguntas.length === 0}>
          {enviando ? "Enviando…" : "Enviar reclamación"}
        </button>
      </form>
    </section>
  );
}
