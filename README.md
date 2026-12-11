# Hitori-System

Sistema gratuito de portfólios profissionais, em português do Brasil, com Next.js, TypeScript e Supabase. O login leva diretamente ao editor; cada conta tem um portfólio.

[Instalação no Ubuntu](docs/instalacao/README.md) · [Recursos, configuração e validação do produto](docs/produto.md)

O editor reúne apresentação, contatos públicos, projetos, experiências, galeria, banners e textos. As seções podem ser renomeadas, ordenadas e ocultadas. Projetos têm capas e blocos com texto, imagens, carrosséis, vídeo do YouTube ou áudio externo. Os cinco templates compartilham o mesmo renderizador da prévia e da publicação. Há personalização de cores, fontes, tema, logo, ícone, largura, cantos e espaçamento.

Contas, rascunhos e imagens ficam no Supabase. A publicação usa um snapshot separado e transacional; editar não altera a página pública. Retirar do ar preserva os dados. O controle de revisão detecta gravações de outra aba. Imagens privadas são entregues pelo servidor somente ao proprietário ou quando fazem parte da publicação atual. Vídeos e áudios não são armazenados ou retransmitidos pela VPS.

| Diretório | Conteúdo |
| --- | --- |
| `apps/web` | Aplicação Next.js, componentes, tokens, fontes configuradas e marcas oficiais |
| `supabase/migrations` | Modelo, RLS, bucket privado e funções transacionais |
| `supabase/tests` | Banco simulado e testes SQL de isolamento para CI |
| `infra/supabase` | Revisão fixa da distribuição oficial Docker |
| `infra/caddy` | Proxy HTTPS e exemplo de subdomínio manual |
| `scripts` | Preparo e entrada única para o Compose |
| `docs` | Instalação, operação, segurança de mídias e aceite |
| `.runtime/supabase` | Configuração privada e volumes gerados no servidor; nunca versionar |

## Desenvolvimento

Use Node.js 24. Na pasta `apps/web`, execute `npm ci`, configure as variáveis de servidor e rode `npm run dev`. São necessários Supabase real, migrações aplicadas e SMTP para testar cadastro e recuperação. Consulte [docs/produto.md](docs/produto.md) para as variáveis adicionais.

```sh
npm test
npm run typecheck
npm run build
```

O workflow `Hitori checks` também verifica as migrações e políticas em PostgreSQL 17 isolado. Os testes do banco simulado não substituem o aceite com Supabase Auth/Storage, SMTP, navegador, DNS e TLS reais.

## Implantação

Use o fluxo documentado em `docs/instalacao/README.md`. O Compose aplica migrações antes de iniciar a aplicação, executa o site como usuário sem privilégios e mantém o armazenamento independente da imagem web. Credenciais privilegiadas existem apenas no servidor. O catálogo `/design-system` exige um UUID explicitamente autorizado em `INTERNAL_USER_IDS`.

O endereço principal é `portfolio.hitori.agency`. Publicações abrem por `/nome-da-pagina`. Subdomínios exigem DNS, certificado e vínculo administrativo ativo; não são criados automaticamente. Preservar site, e-mail e demais serviços da agência.
