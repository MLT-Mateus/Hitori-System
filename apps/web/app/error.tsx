'use client';
export default function ErrorPage({reset}:{reset:()=>void}){return <main className="error-page"><h1>Vamos tentar mais uma vez?</h1><p>Não foi possível carregar esta página agora.</p><button onClick={reset}>Tentar novamente</button><a href="/painel">Voltar ao editor</a></main>}
