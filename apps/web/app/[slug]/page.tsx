import {notFound} from 'next/navigation';
import {publicClient} from '../lib/supabase';
export const dynamic = 'force-dynamic';
export default async function Portfolio({params}:{params:Promise<{slug:string}>}) {
  const {slug} = await params;
  const {data,error} = await publicClient().from('publications').select('name,bio').eq('slug',slug).maybeSingle();
  if(error) throw new Error('Falha ao carregar o portfólio.');
  if(!data) notFound();
  return <article><h1>{data.name}</h1>{data.bio && <p className="bio">{data.bio}</p>}</article>;
}
