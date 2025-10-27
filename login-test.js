// import 'dotenv/config'
import { createClient } from '@supabase/supabase-js'

const supabaseUrl = process.env.SUPABASE_URL || 'https://adlakyhysoekxpvbcaor.supabase.co'
const supabaseAnonKey = process.env.SUPABASE_ANON_KEY || 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...'

const supabase = createClient(supabaseUrl, supabaseAnonKey)

const testEmail = process.env.TEST_EMAIL || 'abdullahjavaid0307@gmail.com'
const testPassword = process.env.TEST_PASSWORD || 'admin123'

async function createUserProfile(userId, nameFallback) {
  try {
    const { data: existing, error: checkError } = await supabase
      .from('user_profiles')
      .select('id')
      .eq('id', userId)
      .maybeSingle()
    if (checkError) return { error: checkError }
    if (existing?.id) return { data: existing }

    const name = (nameFallback && nameFallback.trim()) || `user_${userId.slice(0,8)}`
    const now = new Date().toISOString()
    const { data, error } = await supabase
      .from('user_profiles')
      .insert({ id: userId, name, created_at: now, updated_at: now })
      .select()
      .single()
    return error ? { error } : { data }
  } catch (e) {
    return { error: e }
  }
}

async function createInitialConversation(userId) {
  try {
    const now = new Date().toISOString()
    const { data: convo, error } = await supabase
      .from('conversations')
      .insert({ user_id: userId, title: 'Welcome Conversation', created_at: now, updated_at: now })
      .select()
      .single()
    if (error) return { error }
    const { error: msgErr } = await supabase
      .from('messages')
      .insert({ conversation_id: convo.id, role: 'assistant', content: 'Welcome! How can I help you today?', created_at: now })
    if (msgErr) console.warn('Warning: could not insert welcome message:', msgErr.message)
    return { data: convo }
  } catch (e) {
    return { error: e }
  }
}

async function testLogin() {
  console.log('Starting login test for:', testEmail)

  if (!supabaseUrl || !supabaseAnonKey) {
    console.error('Missing SUPABASE_URL / SUPABASE_ANON_KEY')
    return
  }

  const { data: authData, error: authError } = await supabase.auth.signInWithPassword({
    email: testEmail,
    password: testPassword
  })
  if (authError) {
    console.error('Login failed:', authError.message)
    return
  }
  const user = authData?.user
  if (!user) {
    console.error('No user returned after login')
    return
  }
  console.log('Login OK. user id:', user.id)

  const { data: profile, error: profileErr } = await supabase
    .from('user_profiles')
    .select('*')
    .eq('id', user.id)
    .maybeSingle()

  if (profileErr || !profile) {
    const fallbackName = user.user_metadata?.name || (user.email ? user.email.split('@')[0] : undefined)
    const { error: createErr } = await createUserProfile(user.id, fallbackName)
    if (createErr) {
      console.error('Failed to create user profile:', createErr.message || createErr)
      return
    }
    console.log('Profile created.')
  } else {
    console.log('Profile exists:', { id: profile.id, name: profile.name })
  }

  const { data: conversations, error: convoErr } = await supabase
    .from('conversations')
    .select('id')
    .eq('user_id', user.id)
  if (convoErr) {
    console.error('Error fetching conversations:', convoErr.message)
  } else if (!conversations || conversations.length === 0) {
    console.log('No conversations, creating one...')
    const { error: initErr } = await createInitialConversation(user.id)
    if (initErr) console.error('Failed to create initial conversation:', initErr.message || initErr)
    else console.log('Initial conversation created.')
  } else {
    console.log(`Found ${conversations.length} conversation(s).`)
  }

  await supabase.auth.signOut()
  console.log('Test complete.')
}

testLogin().catch((e) => {
  console.error('Unexpected failure:', e)
})
