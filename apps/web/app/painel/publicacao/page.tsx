import {loadPortfolio} from '../../lib/data';
import {Editor} from '../editor';
export const dynamic='force-dynamic';
export default async function Page(){return <Editor {...await loadPortfolio()} siteUrl={process.env.SITE_URL!} initialPage="publication"/>}
