import { useState } from "react";
import Catalogo from "./pages/Catalogo";
import Reclamacion from "./pages/Reclamacion";
import Panel from "./pages/Panel";
import type { CatalogoPublico } from "./types";

type Pantalla = "catalogo" | "reclamacion" | "panel";

export default function App() {
  const [pantalla, setPantalla] = useState<Pantalla>("catalogo");
  const [objeto, setObjeto] = useState<CatalogoPublico | null>(null);

  return (
    <>
      <header className="barra">
        <strong>Objetos Perdidos · UTP</strong>
        <nav>
          <button className={pantalla !== "panel" ? "activo" : ""} onClick={() => setPantalla("catalogo")}>
            Catálogo público
          </button>
          <button className={pantalla === "panel" ? "activo" : ""} onClick={() => setPantalla("panel")}>
            Panel del funcionario
          </button>
        </nav>
      </header>
      <main>
        {pantalla === "catalogo" && (
          <Catalogo
            onReclamar={(o) => {
              setObjeto(o);
              setPantalla("reclamacion");
            }}
          />
        )}
        {pantalla === "reclamacion" && objeto && (
          <Reclamacion objeto={objeto} onVolver={() => setPantalla("catalogo")} />
        )}
        {pantalla === "panel" && <Panel />}
      </main>
    </>
  );
}
