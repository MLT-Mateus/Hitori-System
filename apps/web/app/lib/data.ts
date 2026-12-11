import 'server-only';
import {redirect} from 'next/navigation';
import {sessionClient} from './supabase';
import {blankDocument,validateDocument} from './document';
export async function requireUser(){const client=await sessionClient();const {data:{user},error}=await client.auth.getUser();if(error||!user)redirect('/login?estado=sessao');return {client,user}}
export async function loadPortfolio(){const {client,user}=await requireUser();const [draft,pub,domains]=await Promise.all([client.from('portfolios').select('*').eq('owner_id',user.id).maybeSingle(),client.from('publications').select('slug,version,active,published_at,source_revision').eq('owner_id',user.id).maybeSingle(),client.from('domain_bindings').select('hostname,status').eq('owner_id',user.id)]);if(draft.error||pub.error||domains.error)throw Error('Não foi possível carregar seus dados.');const document=draft.data?.document?validateDocument(draft.data.document):{...blankDocument(),profile:{...blankDocument().profile,name:draft.data?.name||'',bio:draft.data?.bio||''}};return {document,revision:Number(draft.data?.revision||0),slug:draft.data?.draft_slug||'',publication:pub.data,domains:domains.data||[],email:user.email||''}}
