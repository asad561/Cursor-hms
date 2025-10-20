import { ReactNode, useEffect, useState } from 'react'
import { supabase } from '../lib/supabaseClient'
import { Navigate } from 'react-router-dom'

export function RequireAuth({ children }: { children: ReactNode }) {
  const [loading, setLoading] = useState(true)
  const [isAuthed, setAuthed] = useState(false)

  useEffect(() => {
    let mounted = true
    supabase.auth.getSession().then(({ data }) => {
      if (!mounted) return
      setAuthed(!!data.session)
      setLoading(false)
    })
    const { data: sub } = supabase.auth.onAuthStateChange((_event, session) => {
      setAuthed(!!session)
    })
    return () => {
      mounted = false
      sub.subscription.unsubscribe()
    }
  }, [])

  if (loading) return <div className="p-4">Loading...</div>
  if (!isAuthed) return <Navigate to="/login" replace />
  return <>{children}</>
}
