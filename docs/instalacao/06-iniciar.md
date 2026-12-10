# 06 · Construir, subir e validar

Execute na raiz do projeto depois de configurar os dois domínios principais e o SMTP.

```sh
cd /opt/Hitori-System
sudo sh scripts/compose.sh config --quiet
sudo sh scripts/compose.sh pull --ignore-buildable
sudo sh scripts/compose.sh build web
sudo sh scripts/compose.sh up -d
sudo sh scripts/compose.sh ps -a
sudo sh scripts/compose.sh logs --tail=60 migrate web proxy
curl -fsS https://portfolio.hitori.agency/healthz
```

O serviço `migrate` espera o Storage inicializar o esquema e aplica arquivos SQL em ordem, com transação e registro de versão. `Exited (0)` é o estado esperado desse serviço. Os serviços contínuos devem estar ativos. O endpoint retorna `{"status":"ok"}` quando a aplicação responde. O teste funcional abaixo confirma também Auth, Postgres e HTTPS.

1. Abra o endereço principal, cadastre uma conta e abra a mensagem de confirmação no mesmo navegador. Confirme a entrada no painel.
2. Salve um nome e uma apresentação. Publique com um nome de página disponível. Abra o link por rota em uma janela anônima.
3. Altere a apresentação e salve apenas o rascunho. A janela anônima deve continuar mostrando a última publicação. Publique a alteração e recarregue a página.
4. Habilite o subdomínio pelo guia 05 e abra os dois endereços. Retire do ar e confirme que ambos retornam 404, enquanto o rascunho permanece disponível no painel.
5. Recrie somente o serviço web com `sudo sh scripts/compose.sh up -d --force-recreate web` e confirme que a conta e o rascunho continuam disponíveis.

Para testar o Storage antes do editor multimídia, use uma sessão de teste autenticada e o SDK Supabase para enviar um JPEG a `portfolio-media/<UUID-da-conta>/teste.jpg`. Confirme leitura pelo proprietário e recusa para outra conta ou visitante. Verifique o bucket no banco com `sudo sh scripts/compose.sh exec db psql -U supabase_admin -d postgres -c "SELECT id,public,file_size_limit FROM storage.buckets WHERE id='portfolio-media'"`.

Se o certificado falhar, confira registros A/AAAA, portas e logs do proxy. Se o e-mail falhar, confira o remetente e os logs do serviço `auth`. Se o site responder e o banco estiver indisponível, examine primeiro os serviços `db`, `storage` e `migrate`. [Operação e recuperação](07-operacao.md)
