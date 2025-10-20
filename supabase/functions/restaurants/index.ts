// deno-lint-ignore-file no-explicit-any
// Supabase Edge Function: restaurants
// Methods: GET (list), POST (create), PATCH (block/unblock)

import { createClient } from 'npm:@supabase/supabase-js'

const supabaseUrl = Deno.env.get('SUPABASE_URL')!
const serviceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!

const supabaseAdmin = createClient(supabaseUrl, serviceKey)

function json(status: number, data: any) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { 'content-type': 'application/json' },
  })
}

async function requireSuperAdmin(userId: string) {
  const { data, error } = await supabaseAdmin
    .from('users')
    .select('role')
    .eq('id', userId)
    .single()
  if (error) throw error
  if (!data || data.role !== 'super_admin') {
    throw new Response('Forbidden', { status: 403 })
  }
}

Deno.serve(async (req) => {
  const authHeader = req.headers.get('authorization') || ''
  const jwt = authHeader.startsWith('Bearer ') ? authHeader.slice(7) : undefined

  const supabase = createClient(supabaseUrl, Deno.env.get('SUPABASE_ANON_KEY')!, {
    global: { headers: { Authorization: `Bearer ${jwt}` } },
  })

  const {
    data: { user },
    error: userErr,
  } = await supabase.auth.getUser()
  if (userErr || !user) return json(401, { error: 'unauthorized' })

  const url = new URL(req.url)
  const method = req.method.toUpperCase()

  try {
    if (method === 'GET') {
      await requireSuperAdmin(user.id)
      const { data, error } = await supabaseAdmin
        .from('restaurants')
        .select('*')
        .order('created_at', { ascending: false })
      if (error) throw error
      return json(200, { data })
    }

    if (method === 'POST') {
      await requireSuperAdmin(user.id)
      const body = await req.json()
      const { name, address, phone, email, logo_url } = body
      if (!name) return json(400, { error: 'name is required' })
      const { data, error } = await supabaseAdmin
        .from('restaurants')
        .insert({ name, address, phone, email, logo_url })
        .select('*')
        .single()
      if (error) throw error
      return json(201, { data })
    }

    if (method === 'PATCH') {
      await requireSuperAdmin(user.id)
      const body = await req.json()
      const { id, is_blocked } = body
      if (!id || typeof is_blocked !== 'boolean') {
        return json(400, { error: 'id and is_blocked required' })
      }
      const { data, error } = await supabaseAdmin
        .from('restaurants')
        .update({ is_blocked })
        .eq('id', id)
        .select('*')
        .single()
      if (error) throw error
      return json(200, { data })
    }

    return json(405, { error: 'method not allowed' })
  } catch (err) {
    if (err instanceof Response) return err
    return json(500, { error: (err as Error).message })
  }
})
