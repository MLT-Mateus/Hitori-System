import { NextRequest, NextResponse } from 'next/server';
import { sessionClient } from '../../lib/supabase';
export async function GET(request: NextRequest) {
  const code = request.nextUrl.searchParams.get('code');
  const client = await sessionClient();
  const success = code && !(await client.auth.exchangeCodeForSession(code)).error;
  return NextResponse.redirect(new URL(success ? '/painel' : '/login?estado=link', process.env.SITE_URL));
}
