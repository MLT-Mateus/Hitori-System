import {redirect} from 'next/navigation';
import {sessionClient} from './lib/supabase';
export const dynamic = 'force-dynamic';
export default async function Home() {
  const {data:{user}} = await (await sessionClient()).auth.getUser();
  redirect(user ? '/painel' : '/login');
}
