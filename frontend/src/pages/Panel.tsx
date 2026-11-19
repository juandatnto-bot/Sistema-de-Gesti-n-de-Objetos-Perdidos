// Pantalla 3 — Panel del funcionario para verificar y entregar.
// Bandeja: reclamaciones abiertas (Q05b). Al elegir una se muestra la hoja de
// verificación (QB1) con las respuestas secretas, que solo ve el funcionario.
// Cada botón llama a una operación del backend; las reglas (RN-xx) las aplica
// la base de datos y su mensaje se muestra tal cual.
import { useEffect, useState } from "react";
import { api, fechaLegible } from "../api";
import type { FilaVerificacion, FuncionarioActivo, Persona, ReclamacionAbierta } from "../types";

const ETIQUETA: Record<string, string> = {
  PENDIENTE: "Pendiente",
  EN_VERIFICACION: "En verificación",
  APROBADA: "Aprobada · por entregar",
};

export default function Panel() {
  const [funcionarios, setFuncionarios] = useState<FuncionarioActivo[]>([]);
  const [idFuncionario, setIdFuncionario] = useState<number | "">("");
  const [personas, setPersonas] = useState<Persona[]>([]);
  const [bandeja, setBandeja] = useState<ReclamacionAbierta[]>([]);
  const [actual, setActual] = useState<ReclamacionAbierta | null>(null);
  const [hoja, setHoja] = useState<FilaVerificacion[]>([]);
  const [evaluacion, setEvaluacion] = useState<Record<number, boolean>>({});
  const [observaciones, setObservaciones] = useState("");
  const [idRecibe, setIdRecibe] = useState<number | "">("");
  const [mensaje, setMensaje] = useState("");
  const [error, setError] = useState("");

  const cargarBandeja = () =>
    api.get<ReclamacionAbierta[]>("/consultas/reclamaciones-abiertas").then((filas) => {
      setBandeja(filas);
      return filas;
    });

  useEffect(() => {
    api.get<FuncionarioActivo[]>("/funcionarios").then(setFuncionarios).catch((e: Error) => setError(e.message));
    api.get<Persona[]>("/personas").then(setPersonas).catch(() => {});
    cargarBandeja().catch((e: Error) => setError(e.message));
  }, []);

  async function abrir(r: ReclamacionAbierta) {
    setActual(r);
    setMensaje("");
    setError("");
    setObservaciones("");
    setIdRecibe(r.id_persona);
    const filas = await api.get<FilaVerificacion[]>(`/consultas/reclamaciones/${r.id_reclamacion}/verificacion`);
    setHoja(filas);
    const inicial: Record<number, boolean> = {};
    filas.forEach((f) => {
      if (f.coincide !== null) inicial[f.numero_rasgo] = f.coincide === 1;
    });
    setEvaluacion(inicial);
  }

  async function ejecutar(descripcion: string, accion: () => Promise<unknown>) {
    if (idFuncionario === "") {
      setError("Seleccione el funcionario que realiza la acción.");
      return;
    }
    setError("");
    setMensaje("");
    try {
      await accion();
      const filas = await cargarBandeja();
      const sigue = actual && filas.find((f) => f.id_reclamacion === actual.id_reclamacion);
      if (sigue) await abrir(sigue);
      else setActual(null);
      setMensaje(descripcion);
    } catch (e) {
      setError((e as Error).message);
    }
  }

  const ruta = actual ? `/reclamaciones/${actual.id_reclamacion}` : "";
  const cuerpo = { id_funcionario: idFuncionario, observaciones: observaciones || null };

  return (
    <section>
      <h1>Panel del funcionario</h1>
      <label className="funcionario">
        Funcionario que atiende
        <select value={idFuncionario} onChange={(e) => setIdFuncionario(e.target.value ? Number(e.target.value) : "")}>
          <option value="">— Seleccione —</option>
          {funcionarios.map((f) => (
            <option key={f.id_persona} value={f.id_persona}>
              {f.nombres} {f.apellidos} · {f.cargo}
            </option>
          ))}
        </select>
      </label>

      {mensaje && <p className="exito">{mensaje}</p>}
      {error && <p className="error">{error}</p>}

      <div className="panel">
        <aside>
          <h2>Reclamaciones abiertas ({bandeja.length})</h2>
          <ul className="bandeja">
            {bandeja.map((r) => (
              <li key={r.id_reclamacion}>
                <button
                  className={actual?.id_reclamacion === r.id_reclamacion ? "seleccionada" : ""}
                  onClick={() => abrir(r).catch((e: Error) => setError(e.message))}
                >
                  <span className={`estado ${r.estado}`}>{ETIQUETA[r.estado]}</span>
                  <strong>
                    #{r.id_reclamacion} · {r.objeto}
                  </strong>
                  <small>
                    {r.reclamante} · {fechaLegible(r.fecha_solicitud)}
                  </small>
                </button>
              </li>
            ))}
          </ul>
        </aside>

        <div className="detalle">
          {!actual && <p className="ayuda">Seleccione una reclamación de la bandeja.</p>}
          {actual && (
            <>
              <h2>
                Reclamación #{actual.id_reclamacion} — objeto #{actual.id_objeto}
              </h2>
              <p>
                <strong>{actual.objeto}</strong> · reclama {actual.reclamante} ·{" "}
                <span className={`estado ${actual.estado}`}>{ETIQUETA[actual.estado]}</span>
              </p>

              <table>
                <thead>
                  <tr>
                    <th>#</th>
                    <th>Pregunta</th>
                    <th>Respuesta secreta</th>
                    <th>Respondió</th>
                    <th>¿Coincide?</th>
                  </tr>
                </thead>
                <tbody>
                  {hoja.map((f) => (
                    <tr key={f.numero_rasgo}>
                      <td>{f.numero_rasgo}</td>
                      <td>{f.pregunta}</td>
                      <td className="secreta">{f.respuesta_secreta}</td>
                      <td>{f.respuesta_dada ?? <em>sin respuesta</em>}</td>
                      <td>
                        {actual.estado === "EN_VERIFICACION" && f.respuesta_dada !== null ? (
                          <span className="si-no">
                            <label>
                              <input
                                type="radio"
                                checked={evaluacion[f.numero_rasgo] === true}
                                onChange={() => setEvaluacion({ ...evaluacion, [f.numero_rasgo]: true })}
                              />
                              Sí
                            </label>
                            <label>
                              <input
                                type="radio"
                                checked={evaluacion[f.numero_rasgo] === false}
                                onChange={() => setEvaluacion({ ...evaluacion, [f.numero_rasgo]: false })}
                              />
                              No
                            </label>
                          </span>
                        ) : f.coincide === null ? (
                          "—"
                        ) : f.coincide === 1 ? (
                          "Sí"
                        ) : (
                          "No"
                        )}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>

              <label>
                Observaciones
                <textarea rows={2} value={observaciones} onChange={(e) => setObservaciones(e.target.value)} />
              </label>

              <div className="acciones">
                {actual.estado === "PENDIENTE" && (
                  <button
                    onClick={() =>
                      ejecutar("Verificación iniciada: el objeto quedó EN_VERIFICACION.", () =>
                        api.post(`${ruta}/iniciar-verificacion`, cuerpo),
                      )
                    }
                  >
                    Iniciar verificación
                  </button>
                )}
                {actual.estado === "EN_VERIFICACION" && (
                  <>
                    <button
                      className="secundario"
                      disabled={Object.keys(evaluacion).length === 0}
                      onClick={() =>
                        ejecutar("Evaluación guardada.", () =>
                          api.put(`${ruta}/evaluacion`, {
                            evaluaciones: Object.entries(evaluacion).map(([n, c]) => ({
                              numero_rasgo: Number(n),
                              coincide: c,
                            })),
                          }),
                        )
                      }
                    >
                      Guardar evaluación
                    </button>
                    <button
                      onClick={() =>
                        ejecutar("Reclamación aprobada. Ya puede entregar el objeto.", () =>
                          api.post(`${ruta}/aprobar`, cuerpo),
                        )
                      }
                    >
                      Aprobar
                    </button>
                  </>
                )}
                {(actual.estado === "PENDIENTE" || actual.estado === "EN_VERIFICACION") && (
                  <button
                    className="peligro"
                    onClick={() =>
                      ejecutar("Reclamación rechazada.", () => api.post(`${ruta}/rechazar`, cuerpo))
                    }
                  >
                    Rechazar
                  </button>
                )}
              </div>

              {actual.estado === "APROBADA" && (
                <div className="entrega">
                  <h3>Entregar el objeto</h3>
                  <label>
                    Persona que recibe (puede ser un tercero autorizado)
                    <select
                      value={idRecibe}
                      onChange={(e) => setIdRecibe(e.target.value ? Number(e.target.value) : "")}
                    >
                      {personas.map((p) => (
                        <option key={p.id_persona} value={p.id_persona}>
                          {p.nombres} {p.apellidos} · {p.tipo_documento} {p.numero_documento}
                        </option>
                      ))}
                    </select>
                  </label>
                  <button
                    onClick={() =>
                      ejecutar("Objeto entregado. Ya no aparece en el catálogo público.", () =>
                        api.post("/entregas", {
                          id_reclamacion: actual.id_reclamacion,
                          id_funcionario_entrega: idFuncionario,
                          id_persona_recibe: idRecibe,
                          observaciones: observaciones || null,
                        }),
                      )
                    }
                  >
                    Registrar entrega
                  </button>
                </div>
              )}
            </>
          )}
        </div>
      </div>
    </section>
  );
}
