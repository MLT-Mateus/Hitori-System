import { NextRequest, NextResponse } from 'next/server';
import { sessionClient } from '../../lib/supabase';
export async function GET(request: NextRequest) {
  const code = request.nextUrl.searchParams.get('code');
  const client = await sessionClient();
  const success = code && !(await client.auth.exchangeCodeForSession(code)).error;
  const next=request.nextUrl.searchParams.get('next')==='/redefinir-senha'?'/redefinir-senha':'/painel';
  const response=NextResponse.redirect(new URL(success ? next : '/login?estado=link', process.env.SITE_URL));
  response.headers.set('Cache-Control','no-store');
  response.headers.set('Referrer-Policy','no-referrer');
  return response;
}

