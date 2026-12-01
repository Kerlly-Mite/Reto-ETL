import { useEffect, useState } from 'react'

// La app solo habla con la API; las credenciales de PostgreSQL viven en el servidor.
const BASE = import.meta.env.VITE_API_URL || ''

export async function api(ruta, params = {}) {
  const qs = new URLSearchParams()
  Object.entries(params).forEach(([k, v]) => {
    if (v !== undefined && v !== null && v !== '') qs.set(k, v)
  })
  const url = `${BASE}/api${ruta}${qs.toString() ? '?' + qs : ''}`
  let res
  try {
    res = await fetch(url)
  } catch {
    throw new Error('No se pudo conectar con la API. ¿Está encendido el backend?')
  }
  if (!res.ok) {
    let msg = `Error ${res.status}`
    try { const j = await res.json(); if (j.error) msg = j.error } catch { /* sin cuerpo JSON */ }
    throw new Error(msg)
  }
  return res.json()
}

// Hook de consulta: mantiene el dato anterior mientras recarga y expone loading / error.
export function useApi(ruta, params = {}, refresco = 0) {
  const [estado, setEstado] = useState({ data: null, loading: true, error: null })
  const clave = JSON.stringify(params)
  useEffect(() => {
    let cancelado = false
    if (!ruta) { setEstado({ data: null, loading: false, error: null }); return undefined }
    setEstado((s) => ({ ...s, loading: true, error: null }))
    api(ruta, JSON.parse(clave))
      .then((data) => { if (!cancelado) setEstado({ data, loading: false, error: null }) })
      .catch((e) => { if (!cancelado) setEstado({ data: null, loading: false, error: e.message }) })
    return () => { cancelado = true }
  }, [ruta, clave, refresco])
  return estado
}

export function useDebounced(valor, ms = 250) {
  const [v, setV] = useState(valor)
  useEffect(() => {
    const t = setTimeout(() => setV(valor), ms)
    return () => clearTimeout(t)
  }, [valor, ms])
  return v
}
