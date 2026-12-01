import { useMemo, useState } from 'react'
import { Async, Clasificacion, gbp, num } from './ui.jsx'

const COLUMNAS = [
  ['prioridad', '#'], ['titulo', 'Título'], ['categoria', 'Categoría'], ['precio', 'Precio'],
  ['rating_ol', 'Valoración'], ['votos_ol', 'Votos'], ['indicador', 'Indicador'], ['cumple_regla', 'Clasificación'],
]

// Tabla de detalle: entidades evaluadas, valores de sus indicadores y prioridad. Clic en fila = ficha del libro.
export default function TablaLibros({ estado, onLibro }) {
  const [busqueda, setBusqueda] = useState('')
  const [orden, setOrden] = useState(null)

  const filas = useMemo(() => {
    let f = estado.data?.datos || []
    if (busqueda.trim()) f = f.filter((l) => l.titulo.toLowerCase().includes(busqueda.toLowerCase()))
    if (orden) {
      const { col, dir } = orden
      f = [...f].sort((a, b) => {
        const x = a[col] ?? -Infinity, y = b[col] ?? -Infinity
        return (x < y ? -1 : x > y ? 1 : 0) * dir
      })
    }
    return f
  }, [estado.data, busqueda, orden])

  const clicEncabezado = (col) =>
    setOrden((o) => (o?.col === col ? (o.dir === 1 ? { col, dir: -1 } : null) : { col, dir: 1 }))

  return (
    <Async estado={estado} vacio={(d) => d.datos.length === 0}>
      {() => (
        <>
          <input value={busqueda} onChange={(e) => setBusqueda(e.target.value)} placeholder="Buscar por título…"
                 className="mb-2 w-full rounded-md border border-slate-300 px-2 py-1.5 text-sm md:w-72" />
          <div className="max-h-[420px] overflow-auto rounded-lg border border-slate-200">
            <table className="w-full text-left text-sm">
              <thead className="sticky top-0 bg-slate-100 text-xs uppercase text-slate-600">
                <tr>
                  {COLUMNAS.map(([col, nombre]) => (
                    <th key={col} onClick={() => clicEncabezado(col)} className="cursor-pointer whitespace-nowrap px-2 py-2 hover:bg-slate-200">
                      {nombre}{orden?.col === col ? (orden.dir === 1 ? ' ▲' : ' ▼') : ''}
                    </th>
                  ))}
                </tr>
              </thead>
              <tbody>
                {filas.map((l) => (
                  <tr key={l.book_id} onClick={() => onLibro(l.book_id)}
                      className={`cursor-pointer border-t border-slate-100 hover:bg-teal-50 ${l.cumple_regla ? 'bg-teal-50/40' : ''}`}>
                    <td className="px-2 py-1.5 text-slate-500">{l.prioridad ?? '—'}</td>
                    <td className="px-2 py-1.5 font-medium">{l.titulo}</td>
                    <td className="px-2 py-1.5">{l.categoria}</td>
                    <td className="px-2 py-1.5">{gbp(l.precio)}</td>
                    <td className="px-2 py-1.5">{l.rating_ol == null ? '—' : num(l.rating_ol)}</td>
                    <td className="px-2 py-1.5">{l.votos_ol ?? '—'}</td>
                    <td className="px-2 py-1.5">{l.indicador == null ? '—' : num(l.indicador)}</td>
                    <td className="px-2 py-1.5"><Clasificacion libro={l} /></td>
                  </tr>
                ))}
                {filas.length === 0 && (
                  <tr><td colSpan={8} className="px-2 py-6 text-center text-slate-500">Ningún título coincide con la búsqueda.</td></tr>
                )}
              </tbody>
            </table>
          </div>
          <p className="mt-1 text-xs text-slate-400">{filas.length} libros · clic en un encabezado para ordenar</p>
        </>
      )}
    </Async>
  )
}
