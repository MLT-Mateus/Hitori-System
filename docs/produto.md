# Hitori-System — produto e validação

O código desta versão amplia a base Next.js e Supabase existente. O protótipo estático anterior não é usado para persistir contas ou publicações.

## Recursos

- Cadastro com confirmação, entrada, recuperação e alteração de senha, saída da sessão.
- Um portfólio por conta; editor direto, com apresentação, conteúdo, aparência e prévia.
- Projetos, experiências, galeria, banners, texto e contato em destaque. Seções e itens podem ser renomeados, ocultados, reordenados e removidos com confirmação.
- Projetos com capa, participação, descrição e blocos de texto, imagem, carrossel, vídeo do YouTube ou áudio direto HTTPS (`mp3`, `m4a`, `ogg`, `wav`). Não há upload ou retransmissão de vídeo ou áudio.
- Cinco composições: Essencial, Editorial, Vitrine, Audiovisual e Currículo. Cores, tema, fontes independentes, logo, ícone, largura, cantos e espaçamento.
- Prévia de celular e desktop usa o mesmo `PortfolioRenderer` da página pública.
- Salvamento explícito com revisão otimista: uma aba não sobrescreve alterações de outra. Campos são preservados em falhas. Exportação JSON de emergência contém o rascunho atual e referências de imagens, não os arquivos.
- Publicação transacional, histórico imutável para usuários e retirada do ar sem apagar o rascunho. Nomes anteriores permanecem reservados ao proprietário. Mudança de nome desativa os vínculos de subdomínio para nova verificação.

## Configuração adicional

1. Execute as migrações pelo fluxo existente do Compose. `0002_editor.sql` amplia `0001`, sem alterar a migração já aplicada. Não execute `supabase/tests/bootstrap.sql` em produção: esse arquivo cria apenas um banco simulado para CI.
2. O serviço `web` recebe `SUPABASE_SERVICE_ROLE_KEY` da `SERVICE_ROLE_KEY` privada da distribuição Supabase. Essa chave é usada exclusivamente no servidor para validar envios e entregar imagens. Em execução fora do Compose, defina a variável `SUPABASE_SERVICE_ROLE_KEY` diretamente.
3. `INTERNAL_USER_IDS` é a lista de UUIDs autorizados a acessar `/design-system`. O valor vazio bloqueia o catálogo. O e-mail de login continua privado.
4. Configure SMTP e confirmação obrigatória (`ENABLE_EMAIL_AUTOCONFIRM=false`). Cadastre os retornos exatos `https://portfolio.hitori.agency/auth/callback` e `https://portfolio.hitori.agency/auth/callback?next=/redefinir-senha` na lista permitida do Auth. Abra o link PKCE no mesmo navegador em que solicitou o cadastro ou recuperação.
5. Defina `SITE_URL` com o host público exato, incluindo porta no desenvolvimento. O proxy verifica o Host recebido; preserve o Host original no proxy HTTPS. Não confie em cabeçalhos arbitrários enviados pelo visitante.

## Imagens e privacidade

O bucket `portfolio-media` é privado. A migração revoga o acesso direto dos clientes ao Storage. Todos os envios passam por `/api/uploads`, que exige sessão e Origin do site. Só aceita JPEG, PNG e WebP, até 10 MB e 24 megapixels, com verificação de assinatura, formato e dimensões. A cota de 200 MB por conta é reservada sob bloqueio no banco. Caminhos são imutáveis; substituir imagem cria um novo objeto.

`/api/media/[id]` exige a sessão do proprietário para rascunhos. Com `?portfolio=slug`, verifica a publicação ativa e a referência da imagem na versão corrente antes de entregar os bytes. Respostas usam `no-store`; não existem URLs assinadas públicas duradouras. Retirar do ar bloqueia novas leituras, embora não possa apagar cópias já recebidas por visitantes.

Não existe exclusão física de imagens pela interface nesta versão. Remover uma referência do rascunho preserva arquivos de publicações e histórico; objetos enviados sem uso também contam na cota. A limpeza operacional deve considerar rascunhos, publicações e todas as versões retidas antes de apagar arquivos ou metadados. Cancelar um envio no navegador pode deixar um objeto concluído no servidor; isso não altera a imagem anterior do rascunho.

Fontes são carregadas pelo Google Fonts com fallbacks locais. Em redes sem acesso a esse serviço, a tipografia de fallback mantém a interface utilizável.

## Subdomínio manual

1. Identifique o UUID do proprietário e publique primeiro pelo endereço de rota.
2. Crie somente o registro DNS específico e configure um host no proxy conforme `infra/caddy/clientes/ana-silva.example` (salve com extensão `.caddy`). O proxy repassa `/`, arquivos estáticos e `/api/media/*`; as outras rotas ficam fechadas.
3. Cadastre o vínculo em `domain_bindings` com estado `dns_pending`, depois `tls_pending`. Somente o operador com acesso administrativo ao banco pode alterar esses estados.
4. Verifique o DNS, o certificado e a configuração do proxy, então marque o vínculo como `active` e teste a página. A aplicação só resolve hosts explicitamente ativos e vinculados ao proprietário da publicação. Login e painel não abrem no subdomínio do cliente.
5. Ao renomear o portfólio, valide novamente o proxy e o vínculo. Preserve todos os registros institucionais e de e-mail.

Exemplo administrativo (substitua os valores, nunca execute o exemplo literalmente):

```sql
INSERT INTO public.domain_bindings(hostname,owner_id,status)
VALUES ('ana-silva.hitori.agency','UUID-DO-PROPRIETARIO','dns_pending');
-- Depois da configuração e verificação DNS/TLS:
UPDATE public.domain_bindings SET status='active'
WHERE hostname='ana-silva.hitori.agency';
```

## Verificações

`npm test` executa casos de modelo, links, cores, referências e inspeção de imagens sem Supabase. `npm run typecheck` verifica TypeScript; `npm run build` compila o Next.js. O workflow `Hitori checks` executa essas verificações e aplica as migrações em PostgreSQL 17 com schemas simulados do Supabase, verificando RLS entre duas contas, revisão obsoleta, nome duplicado, escrita direta bloqueada, referência de imagem alheia, separação do rascunho e retirada do ar.

O banco simulado não comprova integração HTTP com Supabase Auth e Storage. O aceite operacional ainda exige Supabase real, SMTP, DNS e servidor: cadastrar duas contas, confirmar e-mails, testar recuperação, enviar imagens e carrossel, acessar a prévia, publicar, trocar capa só no rascunho, verificar a capa antiga pública, publicar nova versão e retirar do ar. Testar teclado, 330 px, celular real, incorporação bloqueada e restauração de backup em ambiente separado. Registrar o que foi efetivamente executado; não confundir build aprovado com implantação funcional.

O arquivo legado infra/traefik/preview.yaml descreve uma demonstração anterior, sem Storage e sem confirmação de e-mail. Ele não é um caminho de instalação desta versão completa. Utilize o Compose oficial e os guias de instalação.

