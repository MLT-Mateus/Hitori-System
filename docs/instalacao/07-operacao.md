# 07 · Operação, backup, restauração e atualização

## Rotina

Execute na raiz da instalação. `stop` preserva os dados e o certificado. As políticas de reinício dos serviços contínuos e o Docker habilitado no systemd permitem a volta após um reboot.

```sh
sudo sh scripts/compose.sh ps -a
sudo sh scripts/compose.sh logs --tail=100 auth web
sudo sh scripts/compose.sh stop
sudo sh scripts/compose.sh up -d
```

## Cópia consistente em janela de manutenção

O procedimento abaixo copia o banco físico, os arquivos do Storage, as chaves de autenticação, as configurações de subdomínios e os volumes nomeados. Banco e objetos precisam representar o mesmo instante. Reserve espaço e faça a primeira restauração de teste antes de depender da cópia. O arquivo contém credenciais e dados de clientes. Transfira o conjunto por canal protegido para armazenamento criptografado fora da máquina.

Execute em uma sessão de administrador no servidor. Ajuste o caminho se instalou em outro diretório. O `trap` tenta reativar o serviço se um comando falhar.

```sh
sudo -i
cd /opt/Hitori-System
(
  set -eu
  umask 077
  dest=$(mktemp -d /var/backups/hitori-XXXXXXXX)
  git -c safe.directory=/opt/Hitori-System rev-parse HEAD > "$dest/revisao-site"
  sh scripts/compose.sh stop
  trap 'sh scripts/compose.sh up -d' EXIT
  tar --numeric-owner --acls --xattrs -cpf "$dest/instalacao.tar" .env .runtime/supabase infra/caddy
  for vol in db-config deno-cache caddy-data caddy-config; do
    docker volume inspect "hitori-system_$vol" >/dev/null
    docker run --rm -v "hitori-system_$vol:/dados:ro" node:24.22.3-bookworm-slim \
      tar --numeric-owner -C /dados -cpf - . > "$dest/$vol.tar"
  done
  (cd "$dest" && sha256sum *.tar revisao-site > SHA256SUMS && sha256sum -c SHA256SUMS)
  printf 'Backup em %s\n' "$dest"
)
exit
```

## Restaurar em uma máquina limpa

Use servidor separado, mesma arquitetura e mesma revisão do banco para a cópia física. Instale as dependências dos guias 01 e 02. Faça o clone do site no guia 03 e confira a revisão indicada em `revisao-site`. Pule a geração de novas chaves. Traga a pasta do backup para o servidor e substitua `/copia/hitori` pelo caminho real. Faça a restauração em um destino novo com os contêineres parados e volumes inéditos.

```sh
sudo -i
set -e
dest=/copia/hitori
(cd "$dest" && sha256sum -c SHA256SUMS)
cd /opt/Hitori-System
test ! -e .runtime/supabase
test "$(git -c safe.directory=/opt/Hitori-System rev-parse HEAD)" = "$(cat "$dest/revisao-site")"
for vol in db-config deno-cache caddy-data caddy-config; do
  if docker volume inspect "hitori-system_$vol" >/dev/null 2>&1; then
    echo "A restauração precisa de um volume novo: $vol"; exit 1
  fi
done
tar --numeric-owner --acls --xattrs -xpf "$dest/instalacao.tar"
for vol in db-config deno-cache caddy-data caddy-config; do
  docker volume create --label com.docker.compose.project=hitori-system \
    --label "com.docker.compose.volume=$vol" "hitori-system_$vol" >/dev/null
  docker run --rm -i -v "hitori-system_$vol:/dados" node:24.22.3-bookworm-slim \
    tar --numeric-owner -C /dados -xpf - < "$dest/$vol.tar"
done
sh scripts/compose.sh config --quiet
sh scripts/compose.sh up -d --build
sh scripts/compose.sh ps -a
exit
```

Valide a restauração com o nome do host apontado para o servidor de ensaio. Confira login, rascunho, página pública e leitura de um objeto já existente. Em um ensaio isolado, direcione e-mails para uma caixa de testes. Mude o DNS público somente na recuperação real.

## Atualizar ou voltar uma versão

1. Identifique o commit em produção, faça o backup e valide a versão nova em uma instalação de ensaio.
2. Para uma atualização do **site**, execute `git pull --ff-only` no branch de implantação. Confira as migrações novas. Em janela de manutenção, rode `sudo sh scripts/compose.sh stop web`, `sudo sh scripts/compose.sh build web`, `sudo sh scripts/compose.sh run --rm migrate` e `sudo sh scripts/compose.sh up -d`. Repita os testes do guia 06.
3. Para uma atualização do **Supabase**, valide o pacote oficial inteiro e as notas da revisão. O instalador recusa substituir uma instalação existente por outra revisão. Prepare uma nova instância em ensaio, migre dados e segredos pelo procedimento da versão e teste a restauração. Uma troca de versão principal do PostgreSQL exige migração compatível.
4. Para voltar apenas o código, reconstrua o commit anterior num checkout limpo com a configuração de produção, depois de verificar compatibilidade do esquema e dos caminhos persistentes. Se a migração for incompatível, restaure o conjunto completo em outro servidor e valide antes de redirecionar o tráfego. Dados criados após o backup precisam ser reconciliados.

O Compose usa volumes e diretórios persistentes. Evite comandos de remoção de volumes durante manutenção. [Atualização do Supabase](https://supabase.com/docs/guides/self-hosting/upgrading)
