import { gbp, num } from './ui.jsx'

// Lectura rápida calculada con los datos que se están viendo (escenario y filtros activos).
// Describe lo observado; no atribuye causalidad.
export default function Hallazgos({ kpis, top, categorias, dispersion }) {
  if (!kpis || !categorias || !dispersion) return null
  const k = kpis.kpis
  const u = dispersion.umbrales
  const cats = categorias.datos
  const lider = [...cats].sort((a, b) => b.priorizados - a.priorizados)[0]
  const sinVal = cats.reduce((s, c) => s + c.sin_valoracion, 0)
  const cercanos = dispersion.datos.filter(
    (d) => !d.cumple_regla && d.rating_ol >= u.rating_min && d.precio > u.precio_max && d.precio <= u.precio_max + 3)
  const primero = top?.datos?.[0]
  const lineas = []
  if (k.libros_totales === 0) {
    lineas.push('No hay libros con los filtros seleccionados.')
  } else {
    lineas.push(`${k.priorizados} de ${k.libros_evaluables} libros evaluables cumplen la regla (${num(k.pct_cumplimiento, 1)}%), con una inversión estimada de ${gbp(k.inversion_total)}.`)
    if (lider && lider.priorizados > 0) lineas.push(`La categoría con más libros priorizados es ${lider.categoria} (${lider.priorizados}).`)
    if (primero) lineas.push(`El primero de la lista es «${primero.titulo}» (indicador ${num(primero.indicador)}).`)
    if (cercanos.length > 0) lineas.push(`${cercanos.length} libro(s) con buena valoración quedan fuera por menos de £3 sobre el precio máximo.`)
    if (sinVal > 0) lineas.push(`${sinVal} libro(s) no tienen valoración y no se pueden evaluar (limitación de la información).`)
  }
  return (
    <ul className="space-y-1 text-sm text-slate-700">
      {lineas.map((l) => <li key={l}>• {l}</li>)}
      <li className="pt-1 text-xs text-slate-400">Análisis descriptivo: no implica relaciones causales. Hallazgos completos en docs/hallazgos.md.</li>
    </ul>
  )
}
