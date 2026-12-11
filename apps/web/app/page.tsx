import {redirect,notFound} from 'next/navigation';
import {headers} from 'next/headers';
import {sessionClient,adminClient} from './lib/supabase';
import {PortfolioRenderer} from './portfolio-renderer';
import {publishedPortfolio} from './lib/public-portfolio';
export const dynamic='force-dynamic';
export default async function Home(){const host=(await headers()).get('host');if(host!==new URL(process.env.SITE_URL!).host){const admin=adminClient();const {data:binding}=await admin.from('domain_bindings').select('owner_id').eq('hostname',host).eq('status','active').maybeSingle();if(!binding)notFound();const {data:pub}=await admin.from('publications').select('slug').eq('owner_id',binding.owner_id).eq('active',true).maybeSingle();if(!pub)notFound();return <PortfolioRenderer document={await publishedPortfolio(pub.slug)} slug={pub.slug}/>};const {data:{user}}=await (await sessionClient()).auth.getUser();redirect(user?'/painel':'/login')}
