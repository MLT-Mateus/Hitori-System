import 'server-only';
import {headers} from 'next/headers';
import {notFound} from 'next/navigation';
import {publicClient,adminClient} from './supabase';
import {validateDocument,blankDocument} from './document';
export async function publishedPortfolio(slug:string){const {data,error}=await publicClient().from('publications').select('slug,name,bio,document').eq('slug',slug).eq('active',true).maybeSingle();if(error)throw Error('Publicação temporariamente indisponível.');if(!data)notFound();const host=(await headers()).get('host');if(host!==new URL(process.env.SITE_URL!).host){const admin=adminClient();const {data:binding}=await admin.from('domain_bindings').select('owner_id').eq('hostname',host).eq('status','active').maybeSingle();if(!binding)notFound();const {data:pub}=await admin.from('publications').select('slug').eq('owner_id',binding.owner_id).eq('active',true).maybeSingle();if(pub?.slug!==slug)notFound()}
 return data.document?validateDocument(data.document):{...blankDocument(),profile:{...blankDocument().profile,name:data.name,bio:data.bio}}}
