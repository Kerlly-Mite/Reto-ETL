import { ETIQUETA_ESC } from './ui.jsx'

const campo = 'w-full rounded-md border border-slate-300 bg-white px-2 py-1.5 text-sm focus:border-teal-600 focus:outline-none'

function Etiqueta({ texto, children }) {
  return (
    <label className="flex flex-col gap-1 text-xs font-medium text-slate-600">
      {texto}
      {children}
    </label>
  )
}

// Slice: escenario / categoría · Dice: combinación de filtros · Restablecer = roll-up a la vista general.
export default function Filtros({ meta, f, set, onReset }) {
  const escenarios = meta?.escenarios || []
  const categorias = meta?.categorias || []
  const estados = { evaluable: 'Con valoración', sin_valoracion: 'Sin valoración', sin_coincidencia: 'Sin coincidencia' }
  return (
    <div className="grid grid-cols-2 gap-3 rounded-xl border border-slate-200 bg-white p-3 shadow-sm md:grid-cols-3 lg:grid-cols-6">
      <Etiqueta texto="Escenario">
        <select className={campo} value={f.escenario} onChange={(e) => set.escenario(e.target.value)}>
          {escenarios.map((e) => <option key={e.escenario} value={e.escenario}>{ETIQUETA_ESC[e.escenario] || e.nombre}</option>)}
        </select>
      </Etiqueta>
      <Etiqueta texto="Categoría">
        <select className={campo} value={f.categoria} onChange={(e) => set.categoria(e.target.value)}>
          <option value="">Todas</option>
          {categorias.map((c) => <option key={c} value={c}>{c}</option>)}
        </select>
      </Etiqueta>
      <Etiqueta texto="Estado de la valoración">
        <select className={campo} value={f.estado} onChange={(e) => set.estado(e.target.value)}>
          <option value="">Todos</option>
          {Object.entries(estados).map(([k, v]) => <option key={k} value={k}>{v}</option>)}
        </select>
      </Etiqueta>
      <Etiqueta texto="Precio desde (£)">
        <input className={campo} type="number" min="0" step="1" placeholder="0" value={f.precioDesde}
               onChange={(e) => set.precioDesde(e.target.value)} />
      </Etiqueta>
      <Etiqueta texto="Precio hasta (£)">
        <input className={campo} type="number" min="0" step="1" placeholder="sin tope" value={f.precioHasta}
               onChange={(e) => set.precioHasta(e.target.value)} />
      </Etiqueta>
      <div className="flex items-end">
        <button onClick={onReset}
                className="w-full rounded-md border border-slate-300 bg-slate-50 px-3 py-1.5 text-sm font-medium text-slate-700 hover:bg-slate-100">
          Restablecer
        </button>
      </div>
    </div>
  )
}
