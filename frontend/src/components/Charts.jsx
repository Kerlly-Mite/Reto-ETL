import {
  Bar, BarChart, CartesianGrid, Legend, ReferenceLine, ResponsiveContainer, Scatter, ScatterChart,
  Tooltip, XAxis, YAxis, ZAxis,
} from 'recharts'
import { Async, COLOR, gbp, num } from './ui.jsx'

function TooltipLibro({ active, payload }) {
  const d = active && payload?.length ? payload[0].payload : null
  if (!d) return null
  return (
    <div className="rounded-md border border-slate-200 bg-white p-2 text-xs shadow">
      <div className="font-semibold">{d.titulo}</div>
      <div className="text-slate-500">{d.categoria}</div>
      <div>Precio: {gbp(d.precio)} · Valoración: {num(d.rating_ol)}</div>
      {d.indicador !== undefined && <div>Indicador: {num(d.indicador)}</div>}
      <div className="mt-1 text-[10px] text-slate-400">Clic para ver el detalle</div>
    </div>
  )
}

// P1 · Barras ordenadas: ¿qué libros comprar primero? (comparar entidades)
export function TopChart({ estado, onLibro }) {
  return (
    <Async estado={estado} vacio={(d) => d.datos.length === 0} mensajeVacio="Ningún libro cumple la regla con estos filtros.">
      {({ datos }) => {
        const filas = datos.map((d) => ({ ...d, etiqueta: d.titulo.length > 26 ? d.titulo.slice(0, 25) + '…' : d.titulo }))
        return (
          <ResponsiveContainer width="100%" height={Math.max(260, filas.length * 30)}>
            <BarChart data={filas} layout="vertical" margin={{ left: 8, right: 16 }}>
              <CartesianGrid strokeDasharray="3 3" horizontal={false} />
              <XAxis type="number" label={{ value: 'Indicador (valoración por cada £10)', position: 'insideBottom', offset: -2, fontSize: 11 }} />
              <YAxis type="category" dataKey="etiqueta" width={170} tick={{ fontSize: 11 }} />
              <Tooltip content={<TooltipLibro />} />
              <Bar dataKey="indicador" fill={COLOR.cumple} cursor="pointer"
                   onClick={(e) => onLibro(e.book_id ?? e.payload?.book_id)} />
            </BarChart>
          </ResponsiveContainer>
        )
      }}
    </Async>
  )
}

// P2 · Barras apiladas: composición por categoría. Clic en una barra = drill-down a esa categoría.
export function CategoriasChart({ estado, onCategoria }) {
  return (
    <Async estado={estado} vacio={(d) => d.datos.length === 0}>
      {({ datos }) => (
        <ResponsiveContainer width="100%" height={280}>
          <BarChart data={datos}>
            <CartesianGrid strokeDasharray="3 3" vertical={false} />
            <XAxis dataKey="categoria" />
            <YAxis allowDecimals={false} label={{ value: 'Libros', angle: -90, position: 'insideLeft', fontSize: 11 }} />
            <Tooltip />
            <Legend />
            {['priorizados', 'no_cumplen', 'sin_valoracion'].map((k, i) => (
              <Bar key={k} dataKey={k} stackId="a" cursor="pointer"
                   name={['Priorizados', 'Evaluados que no cumplen', 'Sin valoración'][i]}
                   fill={[COLOR.cumple, COLOR.noCumple, COLOR.sinVal][i]}
                   onClick={(e) => onCategoria(e.categoria ?? e.payload?.categoria)} />
            ))}
          </BarChart>
        </ResponsiveContainer>
      )}
    </Async>
  )
}

// P3 · Dispersión: precio vs. valoración, con líneas de umbral de la regla.
export function DispersionChart({ estado, onLibro }) {
  return (
    <Async estado={estado} vacio={(d) => d.datos.length === 0}>
      {({ datos, umbrales }) => {
        const cumplen = datos.filter((d) => d.cumple_regla)
        const resto = datos.filter((d) => !d.cumple_regla)
        const minR = Math.floor(Math.min(...datos.map((d) => d.rating_ol), umbrales.rating_min) * 2) / 2
        const alClic = (p) => onLibro(p?.payload?.book_id ?? p?.book_id)
        return (
          <ResponsiveContainer width="100%" height={280}>
            <ScatterChart margin={{ left: 4, right: 16, top: 8 }}>
              <CartesianGrid strokeDasharray="3 3" />
              <XAxis type="number" dataKey="precio" name="Precio" unit=" £" domain={[0, 'auto']}
                     label={{ value: 'Precio (£)', position: 'insideBottom', offset: -2, fontSize: 11 }} />
              <YAxis type="number" dataKey="rating_ol" name="Valoración" domain={[minR, 5]}
                     label={{ value: 'Valoración (1-5)', angle: -90, position: 'insideLeft', fontSize: 11 }} />
              <ZAxis range={[60, 60]} />
              <Tooltip content={<TooltipLibro />} />
              <Legend />
              <ReferenceLine x={umbrales.precio_max} stroke={COLOR.umbral} strokeDasharray="5 4"
                             label={{ value: `≤ £${umbrales.precio_max}`, fontSize: 10, fill: COLOR.umbral, position: 'top' }} />
              <ReferenceLine y={umbrales.rating_min} stroke={COLOR.umbral} strokeDasharray="5 4"
                             label={{ value: `≥ ${umbrales.rating_min}`, fontSize: 10, fill: COLOR.umbral, position: 'right' }} />
              <Scatter name="Cumplen la regla" data={cumplen} fill={COLOR.cumple} cursor="pointer" onClick={alClic} />
              <Scatter name="No cumplen" data={resto} fill={COLOR.noCumple} cursor="pointer" onClick={alClic} />
            </ScatterChart>
          </ResponsiveContainer>
        )
      }}
    </Async>
  )
}
