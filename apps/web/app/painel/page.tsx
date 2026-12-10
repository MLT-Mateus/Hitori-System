import {redirect} from 'next/navigation';
import {logout,saveProfile} from '../actions';
import {sessionClient} from '../lib/supabase';
export const dynamic = 'force-dynamic';
const messages: Record<string,string> = { salvo:'Rascunho salvo.', publicado:'Portfólio publicado.', retirado:'Portfólio retirado do ar.', endereco:'Rascunho salvo. Verifique se o endereço é válido e está disponível.', erro:'Não foi possível salvar. Confira os campos e tente novamente.' };
export default async function Panel({searchParams}:{searchParams:Promise<{estado?:string}>}) {
  const client = await sessionClient();
  const {data:{user}} = await client.auth.getUser();
  if (!user) redirect('/login');
  const [draft,pub] = await Promise.all([client.from('portfolios').select('name,bio,draft_slug').eq('owner_id',user.id).maybeSingle(),
    client.from('publications').select('slug').eq('owner_id',user.id).maybeSingle()]);
  if (draft.error || pub.error) throw new Error('Falha ao abrir o portfólio.');
  const state=(await searchParams).estado;
  return <section><header><img src="/brand/hitori.svg" alt="Hitori" width="99" height="43"/><form action={logout}><button className="secondary">Sair</button></form></header>
    <h1>Meu portfólio</h1>{state && <p role="status">{messages[state]}</p>}
    {pub.data && <p><a href={'/'+pub.data.slug}>Ver página publicada</a></p>}
    <form action={saveProfile}><label>Nome público<input name="name" required maxLength={120} defaultValue={draft.data?.name}/></label>
    <label>Apresentação<textarea name="bio" maxLength={2000} rows={5} defaultValue={draft.data?.bio}/></label>
    <label>Nome da página<input name="slug" maxLength={63} defaultValue={draft.data?.draft_slug ?? pub.data?.slug} placeholder="ana-silva"/></label>
    <div><button name="action" value="save">Salvar rascunho</button> <button className="secondary" name="action" value="publish">Publicar</button></div>
    {pub.data && <button formNoValidate className="secondary" name="action" value="unpublish">Retirar do ar</button>}</form></section>;
}
