# Hitori-System

Base instalável para o sistema de portfólios da Hitori. O Dockerfile constrói a imagem do site. O Docker Compose executa essa imagem, o Supabase auto-hospedado e o proxy HTTPS no mesmo servidor.

[Comece pelo guia de instalação](docs/instalacao/README.md) · [Prompt completo para a Codex](PROMPT-CODEX.md)

| Diretório | Conteúdo |
|---|---|
| `apps/web` | Next.js, TypeScript, marcas fornecidas, Dockerfile e dependências fixadas |
| `infra/supabase` | Revisão imutável da distribuição oficial |
| `supabase/migrations` | Modelo inicial, políticas de acesso, bucket privado e controle de migrações |
| `infra/caddy` | HTTPS, rotas públicas da API e exemplo de subdomínio manual |
| `scripts` | Preparo inicial e entrada única para o Compose |
| `.runtime/supabase` | Gerado no servidor. Contém configuração privada e dados persistentes |

A base inclui cadastro e confirmação por e-mail, login, painel para salvar nome e apresentação, publicação por nome de página e retirada do ar. O exemplo de subdomínio usa essa mesma publicação. O editor de projetos, uploads, carrosséis, prévia, recuperação de senha e catálogo visual completo estão especificados no prompt para a fase de produto. O bucket e suas políticas já fazem parte da instalação.
