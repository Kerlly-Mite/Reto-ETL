import { useApi } from '../api.js'
import { Async, Clasificacion, ETIQUETA_ESC, gbp, num } from './ui.jsx'

// Drill-down: ficha de un libro en los tres escenarios (variantes independientes, no periodos).
export default function LibroModal({ bookId, onCerrar }) {
  const estado = useApi(bookId ? `/libros/${encodeURIComponent(bookId)}` : null, {})
  if (!bookId) return null
  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-slate-900/50 p-4" onClick={onCerrar}>
      <div className="max-h-[90vh] w-full max-w-2xl overflow-auto rounded-xl bg-white p-5 shadow-xl" onClick={(e) => e.stopPropagation()}>
        <Async estado={estado}>
          {({ escenarios }) => (
            <>
              <div className="mb-3 flex items-start justify-between gap-3">
                <div>
                  <h3 className="text-lg font-bold">{escenarios[0].titulo}</h3>
                  <p className="text-sm text-slate-500">{escenarios[0].categoria}</p>
                </div>
                <button onClick={onCerrar} className="rounded-md border border-slate-300 px-2 py-1 text-sm hover:bg-slate-100">Cerrar ✕</button>
              </div>
              <div className="overflow-x-auto">
                <table className="w-full text-left text-sm">
                  <thead className="bg-slate-100 text-xs uppercase text-slate-600">
                    <tr><th className="px-2 py-2">Escenario</th><th className="px-2">Precio</th><th className="px-2">Valoración</th>
                        <th className="px-2">Votos</th><th className="px-2">Indicador</th><th className="px-2">Clasificación</th></tr>
                  </thead>
                  <tbody>
                    {escenarios.map((e) => (
                      <tr key={e.escenario} className="border-t border-slate-100">
                        <td className="px-2 py-1.5 font-medium">{ETIQUETA_ESC[e.escenario]}</td>
                        <td className="px-2">{gbp(e.precio)}</td>
                        <td className="px-2">{e.rating_ol == null ? '—' : num(e.rating_ol)}</td>
                        <td className="px-2">{e.votos_ol ?? '—'}</td>
                        <td className="px-2">{e.indicador == null ? '—' : num(e.indicador)}</td>
                        <td className="px-2"><Clasificacion libro={e} /></td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
              <p className="mt-2 text-xs text-slate-400">Clasificación con los umbrales originales de la regla.</p>
            </>
          )}
        </Async>
      </div>
    </div>
  )
}
