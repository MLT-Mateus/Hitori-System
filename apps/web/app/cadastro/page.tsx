import {AuthForm} from '../auth-form';
export default async function Page({searchParams}:{searchParams:Promise<{estado?:string}>}) {
  return <AuthForm register state={(await searchParams).estado}/>;
}
