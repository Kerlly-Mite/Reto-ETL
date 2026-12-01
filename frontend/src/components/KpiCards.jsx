import { Async, gbp, num } from './ui.jsx'

function Tarjeta({ titulo, valor, detalle, color }) {
  return (
    <div className={`rounded-xl border bg-white p-3 shadow-sm ${color}`}>
      <div className="text-[11px] font-semibold uppercase tracking-wide text-slate-500">{titulo}</div>
      <div className="mt-1 text-2xl font-bold text-slate-900">{valor}</div>
      <div className="mt-0.5 text-xs text-slate-500">{detalle}</div>
    </div>
  )
}

export default function KpiCards({ estado, escenario }) {
  return (
    <Async estado={estado}>
      {({ kpis: k }) => {
        const v = k.variacion_vs_base
        const dvb = escenario === 'base' ? 'Escenario de referencia'
          : `${v > 0 ? '+' : ''}${v} vs. base`
        return (
          <div className="grid grid-cols-2 gap-3 md:grid-cols-3 lg:grid-cols-5">
            <Tarjeta titulo="Libros evaluables" valor={k.libros_evaluables} detalle={`de ${k.libros_totales} libros`} color="border-slate-200" />
            <Tarjeta titulo="Libros priorizados" valor={k.priorizados} detalle={dvb} color="border-teal-300" />
            <Tarjeta titulo="% de cumplimiento" valor={`${num(k.pct_cumplimiento, 1)}%`} detalle="de los evaluables" color="border-sky-300" />
            <Tarjeta titulo="Valoración media" valor={num(k.valoracion_media)} detalle="de los priorizados (1 a 5)" color="border-violet-300" />
            <Tarjeta titulo="Inversión estimada" valor={gbp(k.inversion_total)} detalle="1 unidad de cada priorizado" color="border-amber-300" />
          </div>
        )
      }}
    </Async>
  )
}
