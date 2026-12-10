# 04 · Configurar domínios, Auth, SMTP e arquivos

Na raiz do projeto, crie a configuração da instalação uma única vez.

```sh
cd /opt/Hitori-System
test -e .env || install -m 600 .env.example .env
nano .env
```

Preencha `SITE_HOST` e `API_HOST` com nomes diferentes e sem protocolo. Os demais endereços derivam deles. `SITE_URL` é a origem do painel. `API_EXTERNAL_URL` é o endereço público usado nos e-mails de autenticação. O site fala com a API pelo nome interno `api-gw`. Mantenha o callback no domínio do painel.

Use um provedor SMTP real. Copie do provedor o host, porta, usuário, senha de aplicativo e remetente verificado. Normalmente a porta 587 usa STARTTLS. Ajuste a autenticação do domínio remetente conforme o provedor e libere a conexão de saída até ele. No arquivo dotenv, use aspas simples em senhas com cifrão ou cerquilha para preservar o valor literal. O fluxo da base exige confirmação de e-mail.

As senhas e chaves internas estão em `.runtime/supabase/.env`. O contêiner web recebe somente a chave publicável. Proteja os dois arquivos de ambiente e os backups. Dentro do projeto, use `config --quiet` ao validar a composição para evitar imprimir segredos.

```sh
sudo sh scripts/compose.sh config --quiet
sudo sh scripts/compose.sh config --services
```

O banco mantém usuários, rascunhos, publicações e metadados de arquivos. O bucket privado `portfolio-media` aceita JPEG, PNG, WebP, MP4 e WebM até 50 MiB por arquivo. O primeiro segmento do caminho é o UUID do proprietário. O Storage oficial usa o backend de arquivos no Ubuntu e persiste os objetos em `.runtime/supabase/volumes/storage`. Os dados PostgreSQL ficam em `.runtime/supabase/volumes/db/data`. Assim os uploads são gerenciados pelo Supabase e sobrevivem à reconstrução da imagem web. [Continuar para DNS e HTTPS](05-dominios.md)
