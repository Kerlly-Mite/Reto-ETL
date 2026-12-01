import { useState } from 'react'
import { useApi, useDebounced } from '../api.js'
import { Async, ETIQUETA_ESC, Insignia, gbp, num } from './ui.jsx'

const EFECTO = { entra: ['green', 'Entra'], sale: ['red', 'Sale'], se_mantiene: ['slate', 'Se mantiene'] }

function Tarjeta({ titulo, valor, detalle, fondo = 'bg-slate-50' }) {
  return (
    <div className={`rounded-lg p-3 text-center ${fondo}`}>
      <div className="text-[11px] font-semibold uppercase text-slate-500">{titulo}</div>
      <div className="text-2xl font-bold text-slate-900">{valor}</div>
      <div className="text-xs text-slate-500">{detalle}</div>
    </div>
  )
}

// Simulador: recalcula la regla con otros umbrales. Los cambios son solo parámetros de análisis;
// no se escribe nada en PostgreSQL.
export default function Simulador({ meta, escenarioActivo, refresco, onLibro }) {
  const orig = meta.regla_original
  const precioTope = Math.ceil(meta.rango_precio.max)
  const [esc, setEsc] = useState(escenarioActivo)
  const [rating, setRating] = useState(orig.rating_min)
  const [precio, setPrecio] = useState(orig.precio_max)
  const dRating = useDebounced(rating)
  const dPrecio = useDebounced(precio)
  const estado = useApi('/simulador', { escenario: esc, rating_min: dRating, precio_max: dPrecio }, refresco)
  const modificado = rating !== orig.rating_min || precio !== orig.precio_max || esc !== escenarioActivo

  const reset = () => { setEsc(escenarioActivo); setRating(orig.rating_min); setPrecio(orig.precio_max) }

  return (
    <div>
      <div className="grid gap-4 md:grid-cols-4">
        <label className="text-xs font-medium text-slate-600">
          Escenario a simular
          <select value={esc} onChange={(e) => setEsc(e.target.value)} className="mt-1 w-full rounded-md border border-slate-300 bg-white px-2 py-1.5 text-sm">
            {meta.escenarios.map((e) => <option key={e.escenario} value={e.escenario}>{ETIQUETA_ESC[e.escenario]}</option>)}
          </select>
        </label>
        <label className="text-xs font-medium text-slate-600">
          Valoración mínima: <b className="text-sm text-slate-900">{num(rating, 1)}</b> / 5 <span className="text-slate-400">(original {num(orig.rating_min, 1)})</span>
          <input type="range" min="0" max="5" step="0.1" value={rating} onChange={(e) => setRating(Number(e.target.value))} className="mt-2 w-full accent-teal-700" />
        </label>
        <label className="text-xs font-medium text-slate-600">
          Precio máximo: <b className="text-sm text-slate-900">{gbp(precio)}</b> <span className="text-slate-400">(original {gbp(orig.precio_max)})</span>
          <input type="range" min="0" max={precioTope} step="0.5" value={precio} onChange={(e) => setPrecio(Number(e.target.value))} className="mt-2 w-full accent-teal-700" />
        </label>
        <div className="flex items-end">
          <button onClick={reset} disabled={!modificado}
                  className="w-full rounded-md border border-slate-300 bg-slate-50 px-3 py-1.5 text-sm font-medium text-slate-700 hover:bg-slate-100 disabled:opacity-40">
            Restablecer valores originales
          </button>
        </div>
      </div>

      <div className="mt-4">
        <Async estado={estado}>
          {(d) => (
            <>
              <div className="grid grid-cols-2 gap-3 md:grid-cols-6">
                <Tarjeta titulo="Selección original" valor={d.original.kpis.priorizados} detalle={`≥ ${num(d.original.rating_min, 1)} y ≤ ${gbp(d.original.precio_max)}`} />
                <Tarjeta titulo="Selección simulada" valor={d.simulado.kpis.priorizados} detalle={`≥ ${num(d.simulado.rating_min, 1)} y ≤ ${gbp(d.simulado.precio_max)}`} fondo="bg-emerald-50" />
                <Tarjeta titulo="Entran" valor={d.entran} detalle="cumplen ahora" fondo="bg-emerald-50" />
                <Tarjeta titulo="Salen" valor={d.salen} detalle="dejan de cumplir" fondo="bg-rose-50" />
                <Tarjeta titulo="Inversión" valor={gbp(d.simulado.kpis.inversion_total)} detalle={`original ${gbp(d.original.kpis.inversion_total)}`} />
                <Tarjeta titulo="Valoración media" valor={num(d.simulado.kpis.valoracion_media)} detalle={`original ${num(d.original.kpis.valoracion_media)}`} />
              </div>
              {d.libros.length === 0 ? (
                <p className="mt-4 text-center text-sm text-slate-500">Con estos umbrales ningún libro cumple la regla. Reduzca la valoración mínima o aumente el precio máximo.</p>
              ) : (
                <div className="mt-4 max-h-72 overflow-auto rounded-lg border border-slate-200">
                  <table className="w-full text-left text-sm">
                    <thead className="sticky top-0 bg-slate-100 text-xs uppercase text-slate-600">
                      <tr><th className="px-2 py-2">Libro</th><th>Categoría</th><th>Precio</th><th>Valoración</th><th>Efecto</th><th>Prioridad</th></tr>
                    </thead>
                    <tbody>
                      {d.libros.map((l) => (
                        <tr key={l.book_id} onClick={() => onLibro(l.book_id)} className="cursor-pointer border-t border-slate-100 hover:bg-slate-50">
                          <td className="px-2 py-1.5 font-medium">{l.titulo}</td>
                          <td>{l.categoria}</td><td>{gbp(l.precio)}</td><td>{num(l.rating_ol)}</td>
                          <td><Insignia color={EFECTO[l.efecto][0]}>{EFECTO[l.efecto][1]}</Insignia></td>
                          <td>{l.prioridad_original ?? '—'} → {l.prioridad_simulada ?? '—'}</td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              )}
            </>
          )}
        </Async>
      </div>
    </div>
  )
}
