'use server';
import { redirect } from 'next/navigation';
import { sessionClient } from './lib/supabase';

function field(form: FormData, key: string) { return String(form.get(key) ?? '').trim(); }

export async function login(form: FormData) {
  const client = await sessionClient();
  const { error } = await client.auth.signInWithPassword({email: field(form,'email'), password: String(form.get('password') ?? '')});
  redirect(error ? '/login?estado=erro' : '/painel');
}

export async function signup(form: FormData) {
  const client = await sessionClient();
  const { error } = await client.auth.signUp({email: field(form,'email'), password: String(form.get('password') ?? ''),
    options: { emailRedirectTo: process.env.SITE_URL + '/auth/callback' }});
  redirect(error ? '/cadastro?estado=erro' : '/login?estado=email');
}

export async function logout() {
  const client = await sessionClient();
  await client.auth.signOut({scope: 'local'});
  redirect('/login');
}

export async function saveProfile(form: FormData) {
  const client = await sessionClient();
  const {data:{user}} = await client.auth.getUser();
  if (!user) redirect('/login');
  const name = field(form,'name');
  const bio = field(form,'bio');
  const action = field(form, 'action');
  if (action === 'unpublish') {
    const {error} = await client.from('publications').delete().eq('owner_id',user.id);
    redirect(error ? '/painel?estado=erro' : '/painel?estado=retirado');
  }
  if (!name || name.length > 120 || bio.length > 2000) redirect('/painel?estado=erro');
  const slug = field(form,'slug').toLowerCase();
  const {error} = await client.from('portfolios').upsert({owner_id:user.id,name,bio,draft_slug:slug});
  if (error) redirect('/painel?estado=erro');
  if (action === 'publish') {
    const {error:pubError} = await client.from('publications').upsert({owner_id:user.id,slug,name,bio});
    redirect(pubError ? '/painel?estado=endereco' : '/painel?estado=publicado');
  }
  redirect('/painel?estado=salvo');
}
