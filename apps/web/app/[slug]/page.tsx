import {PortfolioRenderer} from '../portfolio-renderer';
import {publishedPortfolio} from '../lib/public-portfolio';
export const dynamic='force-dynamic';
export async function generateMetadata({params}:{params:Promise<{slug:string}>}){const {slug}=await params;const d=await publishedPortfolio(slug);return {title:d.profile.name+' — Portfólio',description:d.profile.bio,icons:d.appearance.icon?{icon:'/api/media/'+d.appearance.icon.asset+'?portfolio='+slug}:undefined}}
export default async function Page({params}:{params:Promise<{slug:string}>}){const {slug}=await params;const document=await publishedPortfolio(slug);return <PortfolioRenderer document={document} slug={slug}/>}
