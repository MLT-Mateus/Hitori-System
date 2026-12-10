import {login,signup} from './actions';
export function AuthForm({register=false,state}:{register?:boolean,state?:string}) {
  const title = register ? 'Criar conta' : 'Entrar';
  return <section><img src="/brand/hitori.svg" width="99" height="43" alt="Hitori"/><h1>{title}</h1>
    {state && <p role="status">{state === 'email' ? 'Confira seu e-mail para confirmar o cadastro.' : state === 'link' ? 'Abra o link no navegador do cadastro ou entre com sua senha após a confirmação.' : 'Confira os dados e tente novamente.'}</p>}
    <form action={register ? signup : login}><label>E-mail<input type="email" name="email" autoComplete="email" required/></label>
    <label>Senha<input type="password" name="password" autoComplete={register ? 'new-password' : 'current-password'} minLength={register ? 8 : 1} required/></label>
    <button>{title}</button></form><a href={register ? '/login' : '/cadastro'}>{register ? 'Já tenho conta' : 'Criar minha conta'}</a></section>;
}
