import { useMemo, useState } from 'react'
import { useApi } from './api.js'
import Comparacion from './components/Comparacion.jsx'
import { CategoriasChart, DispersionChart, TopChart } from './components/Charts.jsx'
import Filtros from './components/Filtros.jsx'
import Hallazgos from './components/Hallazgos.jsx'
import KpiCards from './components/KpiCards.jsx'
import LibroModal from './components/LibroModal.jsx'
import Simulador from './components/Simulador.jsx'
import TablaLibros from './components/TablaLibros.jsx'
import { COLOR_ESC, ETIQUETA_ESC, Insignia, Panel } from './components/ui.jsx'

export default function App() {
  const [refresco, setRefresco] = useState(0)
  const [escenario, setEscenario] = useState('base')
  const [categoria, setCategoria] = useState('')
  const [estadoVal, setEstadoVal] = useState('')
  const [precioDesde, setPrecioDesde] = useState('')
  const [precioHasta, setPrecioHasta] = useState('')
  const [libroSel, setLibroSel] = useState(null)

  const meta = useApi('/meta', {}, refresco)
  const filtros = useMemo(
    () => ({ escenario, categoria, estado: estadoVal, precio_desde: precioDesde, precio_hasta: precioHasta }),
    [escenario, categoria, estadoVal, precioDesde, precioHasta])

  const kpis = useApi('/kpis', filtros, refresco)
  const top = useApi('/graficos/top', { ...filtros, limit: 10 }, refresco)
  const categorias = useApi('/graficos/categorias', filtros, refresco)
  const dispersion = useApi('/graficos/dispersion', filtros, refresco)
  const libros = useApi('/libros', filtros, refresco)

  const reset = () => { setEscenario('base'); setCategoria(''); setEstadoVal(''); setPrecioDesde(''); setPrecioHasta('') }
  const chips = [
    categoria && `Categoría: ${categoria}`,
    estadoVal && `Estado: ${estadoVal}`,
    precioDesde && `Desde £${precioDesde}`,
    precioHasta && `Hasta £${precioHasta}`,
  ].filter(Boolean)

  const m = meta.data
  const sinResultados = kpis.data && kpis.data.kpis.libros_totales === 0

  return (
    <div className="min-h-screen">
      <header className="bg-slate-900 px-4 py-4 text-white">
        <div className="mx-auto flex max-w-7xl flex-wrap items-center justify-between gap-3">
          <div>
            <h1 className="text-lg font-bold md:text-xl">Libros para una librería con presupuesto limitado</h1>
            <p className="text-xs text-slate-300">¿Qué libros comprar primero? Regla: valoración mínima y precio máximo por libro</p>
          </div>
          <div className="flex flex-wrap items-center gap-2 text-xs">
            <span className="rounded-full px-3 py-1 font-semibold text-white" style={{ backgroundColor: COLOR_ESC[escenario] }}>
              Escenario: {ETIQUETA_ESC[escenario]}
            </span>
            {chips.map((c) => <Insignia key={c} color="blue">{c}</Insignia>)}
            <span className="text-slate-300">Datos actualizados: {m?.ultima_actualizacion || '…'}</span>
            <button onClick={() => setRefresco((r) => r + 1)} className="rounded-md border border-slate-500 px-2 py-1 hover:bg-slate-800">↻ Actualizar</button>
          </div>
        </div>
      </header>

      <main className="mx-auto max-w-7xl space-y-4 px-4 py-4">
        {meta.error && <div className="rounded-lg border border-rose-200 bg-rose-50 p-3 text-sm text-rose-700">⚠ {meta.error}</div>}
        {m && (
          <Filtros meta={m} onReset={reset}
                   f={{ escenario, categoria, estado: estadoVal, precioDesde, precioHasta }}
                   set={{ escenario: setEscenario, categoria: setCategoria, estado: setEstadoVal, precioDesde: setPrecioDesde, precioHasta: setPrecioHasta }} />
        )}

        <KpiCards estado={kpis} escenario={escenario} />

        {sinResultados && (
          <div className="rounded-lg border border-amber-200 bg-amber-50 p-3 text-sm text-amber-800">
            Ningún libro coincide con los filtros activos.{' '}
            <button onClick={reset} className="font-semibold underline">Restablecer filtros</button>
          </div>
        )}

        <div className="grid gap-4 lg:grid-cols-2">
          <Panel titulo="¿Qué libros comprar primero?" subtitulo="Libros priorizados ordenados por indicador (valoración por cada £10). Clic en una barra para ver el libro.">
            <TopChart estado={top} onLibro={setLibroSel} />
          </Panel>
          <Panel titulo="¿Qué categorías concentran la selección?" subtitulo="Composición por categoría. Clic en una barra para filtrar por esa categoría (drill-down).">
            <CategoriasChart estado={categorias} onCategoria={setCategoria} />
          </Panel>
          <Panel titulo="Precio vs. valoración" subtitulo="Las líneas rojas son los umbrales de la regla: los puntos verdes cumplen ambos.">
            <DispersionChart estado={dispersion} onLibro={setLibroSel} />
          </Panel>
          <Panel titulo="Lectura rápida" subtitulo="Resumen calculado con el escenario y los filtros activos.">
            <Hallazgos kpis={kpis.data} top={top.data} categorias={categorias.data} dispersion={dispersion.data} />
          </Panel>
        </div>

        <Panel titulo="Comparación de escenarios" subtitulo="Los escenarios son variantes independientes de los datos; no son periodos y no se suman.">
          <Comparacion refresco={refresco} onLibro={setLibroSel} />
        </Panel>

        <Panel titulo="Simulador de decisiones" subtitulo="¿Qué pasaría si cambian los umbrales? Es solo un cálculo: no modifica los datos guardados en PostgreSQL.">
          {m ? <Simulador key={escenario} meta={m} escenarioActivo={escenario} refresco={refresco} onLibro={setLibroSel} /> : <p className="text-sm text-slate-400">Cargando…</p>}
        </Panel>

        <Panel titulo="Tabla de detalle y libros priorizados" subtitulo="Entidades evaluadas con sus indicadores y clasificación. Clic en una fila para ver el libro en los tres escenarios.">
          <TablaLibros estado={libros} onLibro={setLibroSel} />
        </Panel>

        <footer className="pb-6 text-center text-xs text-slate-400">
          Fuentes: {m?.fuentes?.a} · {m?.fuentes?.b} · Última consulta: {m?.consultado_en}
        </footer>
      </main>

      <LibroModal bookId={libroSel} onCerrar={() => setLibroSel(null)} />
    </div>
  )
}
