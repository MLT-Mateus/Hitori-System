import { createServerClient } from '@supabase/ssr';
import { createClient } from '@supabase/supabase-js';
import { cookies } from 'next/headers';
import 'server-only';

function config() {
  const url = process.env.SUPABASE_INTERNAL_URL;
  const key = process.env.SUPABASE_PUBLISHABLE_KEY;
  if (!url || !key) throw new Error('Configure o Supabase no Compose.');
  return { url, key };
}

export function publicClient() {
  const { url, key } = config();
  return createClient(url, key, { auth: { persistSession: false, autoRefreshToken: false } });
}

export function adminClient(){const {url}=config();const key=process.env.SUPABASE_SERVICE_ROLE_KEY;if(!key)throw Error('Configure SUPABASE_SERVICE_ROLE_KEY no servidor.');return createClient(url,key,{auth:{persistSession:false,autoRefreshToken:false}})}

export async function sessionClient() {
  const { url, key } = config();
  const jar = await cookies();
  return createServerClient(url, key, {
    cookies: {
      getAll: () => jar.getAll(),
      setAll: (changes) => {
        for (const { name, value, options } of changes) {
          try { jar.set(name, value, options); } catch { /* A renderização é somente leitura. */ }
        }
      }
    }
  });
}

