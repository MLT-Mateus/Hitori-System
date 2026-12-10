import { createServerClient } from '@supabase/ssr';
import { NextRequest, NextResponse } from 'next/server';

// Renova a sessão antes da renderização, onde o Next já impede escrever cookies.
export async function proxy(request: NextRequest) {
  let response = NextResponse.next({ request });
  if (!request.cookies.getAll().some(({ name }) => name.startsWith('sb-'))) return response;
  const client = createServerClient(
    process.env.SUPABASE_INTERNAL_URL!,
    process.env.SUPABASE_PUBLISHABLE_KEY!,
    {
      cookies: {
        getAll: () => request.cookies.getAll(),
        setAll(changes) {
          for (const { name, value } of changes) request.cookies.set(name, value);
          response = NextResponse.next({ request });
          for (const { name, value, options } of changes) response.cookies.set(name, value, options);
        }
      }
    }
  );
  await client.auth.getUser();
  return response;
}

export const config = { matcher: ['/', '/painel/:path*'] };
