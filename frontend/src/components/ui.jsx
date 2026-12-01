// Colores con significado consistente en toda la app:
// verde azulado = cumple la regla · gris = no cumple · ámbar = sin valoración (no evaluable)
export const COLOR = { cumple: '#0f766e', noCumple: '#94a3b8', sinVal: '#f59e0b', umbral: '#be123c' }
export const COLOR_ESC = { base: '#475569', cambio_decision: '#d97706', duplicado: '#059669' }
export const ETIQUETA_ESC = {
  base: 'Base',
  cambio_decision: 'Cambio que altera la decisión',
  duplicado: 'Cambio que conserva la decisión',
}
export const CORTA_ESC = { base: 'Base', cambio_decision: 'Cambio', duplicado: 'Conservación' }

export const gbp = (n) => (n === null || n === undefined ? '—' : `£${Number(n).toFixed(2)}`)
export const num = (n, d = 2) => (n === null || n === undefined ? '—' : Number(n).toFixed(d))

export function Panel({ titulo, subtitulo, children, className = '' }) {
  return (
    <section className={`rounded-xl border border-slate-200 bg-white p-4 shadow-sm ${className}`}>
      {titulo && <h2 className="text-sm font-semibold text-slate-900">{titulo}</h2>}
      {subtitulo && <p className="mb-3 text-xs text-slate-500">{subtitulo}</p>}
      {children}
    </section>
  )
}

// Maneja estados de carga, error y ausencia de resultados para cualquier consulta.
export function Async({ estado, children, vacio, mensajeVacio = 'Sin resultados para los filtros seleccionados.' }) {
  if (estado.error) {
    return <div className="rounded-lg border border-rose-200 bg-rose-50 p-3 text-sm text-rose-700">⚠ {estado.error}</div>
  }
  if (!estado.data) return <div className="py-8 text-center text-sm text-slate-400">Cargando…</div>
  if (vacio && vacio(estado.data)) {
    return <div className="py-8 text-center text-sm text-slate-500">{mensajeVacio}</div>
  }
  return <div className={estado.loading ? 'opacity-60 transition-opacity' : ''}>{children(estado.data)}</div>
}

export function Insignia({ children, color = 'slate' }) {
  const mapa = {
    teal: 'bg-teal-100 text-teal-800', slate: 'bg-slate-100 text-slate-600', amber: 'bg-amber-100 text-amber-800',
    green: 'bg-emerald-100 text-emerald-800', red: 'bg-rose-100 text-rose-800', blue: 'bg-sky-100 text-sky-800',
  }
  return <span className={`inline-block whitespace-nowrap rounded-full px-2 py-0.5 text-xs font-medium ${mapa[color]}`}>{children}</span>
}

export function Clasificacion({ libro }) {
  if (libro.cumple_regla) return <Insignia color="teal">Prioritario #{libro.prioridad}</Insignia>
  if (libro.estado === 'evaluable') return <Insignia>No cumple</Insignia>
  return <Insignia color="amber">Sin valoración</Insignia>
}
