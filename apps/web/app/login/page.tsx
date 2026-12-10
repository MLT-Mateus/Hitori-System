import {AuthForm} from '../auth-form';
export default async function Page({searchParams}:{searchParams:Promise<{estado?:string}>}) {
  return <AuthForm state={(await searchParams).estado}/>;
}
