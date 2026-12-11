# Prompt de implementação · Hitori-System

Você está trabalhando no repositório privado do **Hitori-System**, um sistema gratuito da Hitori para criação e publicação de portfólios profissionais. A pessoa responsável vai revisar o planejamento e depois detalhar as páginas uma a uma. Leia o README, o código e os guias existentes. Apresente o mapa de páginas e o que falta construir. Na fase de implementação, preserve o que já funciona e desenvolva o produto usando essa base.

## Experiência do cliente

A entrada é o login, com cadastro por e-mail e senha, confirmação e recuperação de acesso. Logo após entrar, o cliente deve poder cadastrar seu conteúdo em **Meu portfólio**. Dispense página comercial, planos e pagamentos. Escreva a interface em português do Brasil.

O cliente informa nome público, apresentação profissional, contatos voluntariamente públicos, foto opcional e banner opcional. Ofereça seções editáveis de projetos, experiências, banners, galeria e texto livre. Permita adicionar, renomear, reordenar, ocultar, reexibir e remover seções. Cada projeto pode ter título, capa, papel do profissional, texto aberto, fotos, vídeos próprios e carrosséis ordenados. Um portfólio com apenas nome e um projeto deve parecer completo. O e-mail de acesso só aparece na página pública quando informado explicitamente como contato.

No painel, mantenha **Meu portfólio**, **Publicação** e **Minha conta** ao alcance do usuário. Inclua prévia privada em celular e desktop, salvar rascunho, publicar alterações e retirar do ar. Exiba o estado da edição e do upload. Publicar cria uma versão consistente. Uma mudança em rascunho, inclusive substituição de mídia, preserva a publicação anterior até a próxima publicação.

## Nomes e rotas

Use `Hitori-System` para projeto e diretório. A grafia proposta para o host é `portfolio.hitori.agency`; o briefing também menciona `portifolio.hitori.agency`. Centralize a escolha na configuração. Use **nome da página** na interface e `slug` no código. Sugira um nome a partir do usuário, valide unicidade, sintaxe DNS e nomes reservados, incluindo serviços e subdomínios da agência. Explique o efeito de renomear.

| Rota | Finalidade |
|---|---|
| `/`, `/login` | Entrada no host principal e encaminhamento de quem tem sessão para o painel |
| `/cadastro` | Criar conta e confirmar e-mail |
| `/recuperar-senha`, `/redefinir-senha` | Solicitar link e definir a nova senha |
| `/auth/callback` | Concluir o fluxo correto de autenticação |
| `/painel` | Editor de apresentação, mídias, seções e ordem dos conteúdos |
| `/painel/preview` | Prévia privada com o mesmo componente usado na publicação |
| `/painel/publicacao` | Endereços, situação do DNS, publicar, atualizar ou retirar do ar |
| `/painel/conta` | Dados privados e segurança da conta |
| `/design-system` | Catálogo interno de componentes reais |
| `/[slug]` | Versão publicada no domínio principal |
| `https://[slug].hitori.agency/` | Mesma publicação via subdomínio manualmente habilitado |
| `/healthz` | Verificação técnica do site |

Preveja sessão expirada, link vencido, página inexistente, portfólio fora do ar, formulário inválido, primeiro acesso, upload interrompido e tentativa de uso de um endereço ocupado. O link por rota funciona após a publicação, mesmo enquanto o DNS do cliente está pendente.

## Identidade e interação

A **JobForged** é referência para a hierarquia do catálogo, clareza de inputs, organização de formulários, menus laterais e demonstração dos estados de componentes. Reinterprete a estrutura para um produto de portfólios com identidade própria, usando exemplos como adicionar projeto, trocar capa e publicar alterações. [Catálogo de referência](https://test.jobforged.com/design-system)

A **Hitori** é a referência visual principal. Observe o site em desktop e celular para definir composição, tipografia, cores dos botões, animações e transições. A consulta inicial encontrou uma verificação de navegador. Valide esses detalhes pelo site ou por capturas do responsável e registre quais escolhas ainda são propostas. Preserve o ícone e a assinatura horizontal oficiais em `apps/web/public/brand`. O SVG inclui `#16E2E1` e `#444444`. Use foco visível, rótulos persistentes, navegação por teclado, alternativa ao arrastar, contraste legível e respeito à preferência por movimento reduzido. [Site da Hitori](https://hitori.agency/)

## Arquitetura obrigatória

- A aplicação web usa Next.js e TypeScript. O Dockerfile multiestágio instala pelo lockfile, compila e gera a imagem de execução com usuário sem privilégios. O Docker Compose constrói a imagem do site e coordena os contêineres do sistema, do proxy e do **Supabase auto-hospedado no Ubuntu**.
- Use a distribuição Docker oficial do Supabase em revisão fixa. Use Auth para credenciais, PostgreSQL para dados estruturados e Storage para **todo arquivo enviado pelo usuário**. Fotos, banners, carrosséis e vídeos entram pela API do Storage. O backend de arquivos persiste em volume do servidor, independente da imagem do site.
- Use o modelo de portfólios privados, seções ordenadas, referências de mídia e publicação independente. Amplie a base com migrações versionadas. Aplique RLS por proprietário no banco e no Storage. Libere ao visitante apenas dados e arquivos da versão publicada, com expiração e invalidação documentadas quando houver URLs assinadas. Preserve mídias em uso por publicações durante edições. Teste isolamento com duas contas.
- Separe o endereço público da API do endereço interno entre contêineres. Mantenha chaves privadas fora do navegador e das imagens. Somente o proxy publica portas dos serviços web. Caddy termina HTTPS e direciona os hosts explicitamente configurados. Studio, pooler e PostgreSQL ficam restritos à rede apropriada.
- O administrador pode cadastrar cada subdomínio na Hostinger. Documente verificação de DNS e certificado antes de mostrá-lo como ativo. A aplicação deve funcionar com um único renderizador para os dois endereços. Preserve site institucional, e-mail e registros existentes.

## Instalação e operação fazem parte da entrega

Mantenha como entrada o índice `docs/instalacao/README.md`. Para **cada dependência**, explique onde roda, versão suportada ou fixada, como instalar em máquina limpa, comando para conferir e resultado esperado. Use subarquivos em ordem. Inclua identificação real do Ubuntu por `/etc/os-release`, rede e capacidade, Docker Engine/CLI/Buildx/Compose pelo repositório oficial, acesso ao GitHub privado, revisão e preparo do Supabase, SMTP, variáveis, migrações, buckets, compilação, primeira subida, DNS Hostinger, TLS, verificação funcional, diagnóstico, backup, restauração e atualização. Atualize os guias junto com qualquer mudança de imagem ou comando. Destaque o que depende de credenciais ou ação do operador.

## Aceite

Em um Ubuntu limpo suportado, uma pessoa deve conseguir seguir os guias, iniciar o sistema e entrar pelo domínio com HTTPS. Comprove o percurso cadastro → confirmação → editor → projeto com carrossel e vídeo → prévia → publicação por rota e por subdomínio. Verifique que rascunhos e arquivos privados só abrem para o proprietário. Troque uma capa no rascunho, publique e depois retire do ar. Confira que recriar o contêiner web preserva contas, conteúdo e arquivos. Teste restauração em ambiente separado e diferencie testes efetivamente executados dos que dependem de DNS, SMTP ou servidor real.


## Decisões posteriores ao briefing inicial

A grafia confirmada é Hitori e o host é portfolio.hitori.agency. Vídeo e áudio são externos, incorporados por links suportados. Não implementar upload de vídeo ou áudio. A implementação atual e seus limites estão em docs/produto.md; esse documento substitui descrições desatualizadas de recursos nesta especificação inicial.

