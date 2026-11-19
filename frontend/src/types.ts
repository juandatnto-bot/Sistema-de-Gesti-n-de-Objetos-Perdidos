// Interfaces que reflejan EXACTAMENTE las columnas de la base (db/01_schema.sql).
// Convenciones de tipos:
//   INT / TINYINT / SMALLINT  -> number
//   TINYINT(1) (0/1)          -> 0 | 1
//   VARCHAR / CHAR / TEXT     -> string
//   DATETIME / DATE           -> string (la API los envía en formato ISO 8601)
//   columna NULL              -> T | null

// ---------------------------------------------------------------- tablas
export interface Persona {
  id_persona: number;
  tipo_documento: "CC" | "TI" | "CE" | "PA";
  numero_documento: string;
  nombres: string;
  apellidos: string;
  correo: string;
  telefono: string | null;
}

export interface Funcionario {
  id_persona: number;
  cargo: string;
  dependencia: string;
  fecha_vinculacion: string;
  activo: 0 | 1;
}

export interface Solicitante {
  id_persona: number;
  codigo_institucional: string | null;
  programa: string | null;
  vinculo: "ESTUDIANTE" | "DOCENTE" | "ADMINISTRATIVO" | "EXTERNO";
}

export interface TipoObjeto {
  id_tipo: number;
  nombre: string;
  plazo_disposicion_dias: number;
}

export interface Lugar {
  id_lugar: number;
  nombre: string;
  edificio: string;
}

export type CodigoEstadoObjeto = "DISPONIBLE" | "EN_VERIFICACION" | "ENTREGADO" | "DISPUESTO";
export type CodigoEstadoReclamacion =
  | "PENDIENTE"
  | "EN_VERIFICACION"
  | "APROBADA"
  | "RECHAZADA"
  | "CANCELADA";
export type CodigoEstadoReporte = "ABIERTO" | "CON_COINCIDENCIA" | "CERRADO";

export interface EstadoObjeto {
  id_estado: number;
  codigo: CodigoEstadoObjeto;
  descripcion: string;
}

export interface EstadoReclamacion {
  id_estado: number;
  codigo: CodigoEstadoReclamacion;
  descripcion: string;
}

export interface EstadoReporte {
  id_estado: number;
  codigo: CodigoEstadoReporte;
  descripcion: string;
}

export interface Objeto {
  id_objeto: number;
  id_tipo: number;
  id_lugar: number;
  id_estado: number;
  id_funcionario_registro: number;
  descripcion_publica: string;
  descripcion_interna: string;
  fecha_hallazgo: string;
  fecha_registro: string;
  foto_url: string | null;
  observaciones: string | null;
}

export interface RasgoOculto {
  id_objeto: number;
  numero_rasgo: number;
  pregunta: string;
  respuesta_secreta: string;
}

export interface HistorialEstado {
  id_objeto: number;
  numero_secuencia: number;
  id_estado: number;
  id_funcionario: number;
  fecha_cambio: string;
  motivo: string;
}

export interface Reclamacion {
  id_reclamacion: number;
  id_objeto: number;
  id_persona: number;
  id_estado: number;
  id_funcionario_verifica: number | null;
  fecha_solicitud: string;
  informacion_verificacion: string;
  observaciones: string | null;
  fecha_resolucion: string | null;
  aprobada_objeto: number | null; // columna generada
}

export interface RespuestaRasgo {
  id_reclamacion: number;
  numero_rasgo: number;
  id_objeto: number;
  respuesta_dada: string;
  coincide: 0 | 1 | null;
}

export interface Entrega {
  id_entrega: number;
  id_objeto: number;
  id_reclamacion: number;
  id_funcionario_entrega: number;
  id_persona_recibe: number;
  fecha_entrega: string;
  observaciones: string | null;
}

export interface ReportePerdida {
  id_reporte: number;
  id_persona: number;
  id_tipo: number;
  id_lugar: number | null;
  id_estado: number;
  descripcion: string;
  fecha_perdida: string;
  fecha_reporte: string;
}

export interface Coincidencia {
  id_reporte: number;
  id_objeto: number;
  id_funcionario: number;
  fecha_cruce: string;
  resultado: "POSIBLE" | "CONFIRMADA" | "DESCARTADA";
  observaciones: string | null;
}

export interface DisposicionFinal {
  id_disposicion: number;
  id_objeto: number;
  id_funcionario_autoriza: number;
  tipo_disposicion: "DONACION" | "DESTRUCCION" | "ENTREGA_AUTORIDAD";
  fecha_disposicion: string;
  observaciones: string | null;
}

export interface Donacion {
  id_disposicion: number;
  entidad_beneficiaria: string;
  nit_beneficiaria: string;
}

export interface Destruccion {
  id_disposicion: number;
  metodo: string;
  numero_acta: string;
}

export interface EntregaAutoridad {
  id_disposicion: number;
  autoridad: string;
  numero_oficio: string;
}

// ---------------------------------------------------------------- vista
// v_catalogo_publico: solo columnas públicas (RN-30)
export interface CatalogoPublico {
  id_objeto: Objeto["id_objeto"];
  tipo: TipoObjeto["nombre"];
  descripcion_publica: Objeto["descripcion_publica"];
  fecha_hallazgo: Objeto["fecha_hallazgo"];
  lugar: Lugar["nombre"];
  edificio: Lugar["edificio"];
  foto_url: Objeto["foto_url"];
  estado: Extract<CodigoEstadoObjeto, "DISPONIBLE" | "EN_VERIFICACION">;
}

// ---------------------------------------------- resultados de consultas usadas
// GET /catalogo/{id}/preguntas: pregunta sin la respuesta secreta
export type PreguntaPublica = Pick<RasgoOculto, "numero_rasgo" | "pregunta">;

// GET /funcionarios
export type FuncionarioActivo = Pick<Persona, "id_persona" | "nombres" | "apellidos"> &
  Pick<Funcionario, "cargo">;

// GET /consultas/reclamaciones-abiertas (Q05b)
export type ReclamacionAbierta = Pick<
  Reclamacion,
  "id_reclamacion" | "id_objeto" | "id_persona" | "fecha_solicitud"
> & {
  objeto: Objeto["descripcion_publica"];
  estado: CodigoEstadoReclamacion;
  reclamante: string;
};

// GET /consultas/reclamaciones/{id}/verificacion (QB1)
export type FilaVerificacion = Pick<RasgoOculto, "numero_rasgo" | "pregunta" | "respuesta_secreta"> & {
  respuesta_dada: RespuestaRasgo["respuesta_dada"] | null;
  coincide: RespuestaRasgo["coincide"];
};
