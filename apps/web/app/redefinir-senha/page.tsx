import {requireUser} from '../lib/data';
import {AuthForm} from '../auth-form';
export default async function Page(){await requireUser();return <AuthForm mode="reset"/>}
