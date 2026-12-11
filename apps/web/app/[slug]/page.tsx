import {PortfolioRenderer} from '../portfolio-renderer';
import {publishedPortfolio} from '../lib/public-portfolio';
export const dynamic='force-dynamic';
export default async function Page({params}:{params:Promise<{slug:string}>}){const {slug}=await params;const document=await publishedPortfolio(slug);return <PortfolioRenderer document={document} slug={slug}/>}
