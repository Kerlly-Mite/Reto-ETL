import { useState } from 'react'
import { Bar, BarChart, CartesianGrid, Cell, LabelList, ResponsiveContainer, Tooltip, XAxis, YAxis } from 'recharts'
import { useApi } from '../api.js'
import { Async, COLOR_ESC, CORTA_ESC, ETIQUETA_ESC, Insignia, gbp, num } from './ui.jsx'

const EFECTO = {
  entra: ['green', 'Entra'], sale: ['red', 'Sale'], cambia_posicion: ['amber', 'Cambia de posición'],
}

function Resumen({ titulo, valor, color }) {
  return (
    <div className="rounded-lg border border-slate-200 p-2 text-center">
      <div className="text-xl font-bold" style={{ color }}>{valor}</div>
      <div className="text-[11px] text-slate-500">{titulo}</div>
    </div>
  )
}

// P4 · Comparación de escenarios (variantes independientes: no se suman ni representan periodos).
export default function Comparacion({ refresco, onLibro }) {
  const [variante, setVariante] = useState('cambio_decision')
  const estado = useApi('/escenarios/comparacion', { escenario: variante }, refresco)

  return (
    <div>
      <div className="mb-3 flex flex-wrap gap-2">
        {['cambio_decision', 'duplicado'].map((v) => (
          <button key={v} onClick={() => setVariante(v)}
                  className={`rounded-full border px-3 py-1 text-sm font-medium ${variante === v ? 'text-white' : 'bg-white text-slate-700 hover:bg-slate-50'}`}
                  style={variante === v ? { backgroundColor: COLOR_ESC[v], borderColor: COLOR_ESC[v] } : {}}>
            Base vs. {ETIQUETA_ESC[v]}
          </button>
        ))}
      </div>
      <Async estado={estado}>
        {({ kpis, resumen, afectados, cambios_datos: cambios }) => {
          const r = Object.fromEntries(resumen.map((x) => [x.efecto, x.libros]))
          const datos = kpis.map((k) => ({ ...k, nombre: CORTA_ESC[k.escenario] }))
          return (
            <div className="grid gap-4 lg:grid-cols-2">
              <div>
                <p className="mb-1 text-xs text-slate-500">Libros priorizados por escenario (umbrales originales)</p>
                <ResponsiveContainer width="100%" height={220}>
                  <BarChart data={datos}>
                    <CartesianGrid strokeDasharray="3 3" vertical={false} />
                    <XAxis dataKey="nombre" />
                    <YAxis allowDecimals={false} />
                    <Tooltip formatter={(v) => [v, 'Priorizados']} />
                    <Bar dataKey="priorizados">
                      {datos.map((d) => <Cell key={d.escenario} fill={COLOR_ESC[d.escenario]} fillOpacity={d.escenario === 'base' || d.escenario === variante ? 1 : 0.3} />)}
                      <LabelList dataKey="priorizados" position="top" />
                    </Bar>
                  </BarChart>
                </ResponsiveContainer>
                <div className="mt-2 grid grid-cols-4 gap-2">
                  <Resumen titulo="Entran" valor={r.entra ?? 0} color="#059669" />
                  <Resumen titulo="Salen" valor={r.sale ?? 0} color="#be123c" />
                  <Resumen titulo="Cambian de posición" valor={r.cambia_posicion ?? 0} color="#d97706" />
                  <Resumen titulo="Sin cambio" valor={r.sin_cambio ?? 0} color="#475569" />
                </div>
              </div>

              <div className="space-y-3">
                <div>
                  <h3 className="mb-1 text-xs font-semibold text-slate-700">Libros afectados</h3>
                  {afectados.length === 0 ? (
                    <div className="rounded-lg border border-emerald-200 bg-emerald-50 p-3 text-sm text-emerald-800">
                      ✓ Ningún libro entra, sale ni cambia de posición: la decisión se conserva (misma lista y mismo orden que el base).
                    </div>
                  ) : (
                    <table className="w-full text-left text-sm">
                      <thead className="text-xs uppercase text-slate-500">
                        <tr><th className="py-1">Libro</th><th>Efecto</th><th>Prioridad</th></tr>
                      </thead>
                      <tbody>
                        {afectados.map((a) => (
                          <tr key={a.book_id} onClick={() => onLibro(a.book_id)} className="cursor-pointer border-t border-slate-100 hover:bg-slate-50">
                            <td className="py-1.5 font-medium">{a.titulo}</td>
                            <td><Insignia color={EFECTO[a.efecto][0]}>{EFECTO[a.efecto][1]}</Insignia></td>
                            <td>{a.prioridad_base ?? '—'} → {a.prioridad_escenario ?? '—'}</td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  )}
                </div>
                <div>
                  <h3 className="mb-1 text-xs font-semibold text-slate-700">Datos de entrada que cambiaron (explican la diferencia)</h3>
                  {cambios.length === 0 ? (
                    <p className="text-sm text-slate-500">Ningún valor de entrada difiere del base: el registro duplicado se eliminó en la limpieza del ETL.</p>
                  ) : (
                    <table className="w-full text-left text-sm">
                      <thead className="text-xs uppercase text-slate-500">
                        <tr><th className="py-1">Libro</th><th>Precio base → escenario</th><th>Indicador</th></tr>
                      </thead>
                      <tbody>
                        {cambios.map((c) => (
                          <tr key={c.book_id} className="border-t border-slate-100">
                            <td className="py-1.5 font-medium">{c.titulo}</td>
                            <td>{gbp(c.precio_base)} → {gbp(c.precio_escenario)}</td>
                            <td>{num(c.indicador_base)} → {num(c.indicador_escenario)}</td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  )}
                </div>
              </div>
            </div>
          )
        }}
      </Async>
    </div>
  )
}
