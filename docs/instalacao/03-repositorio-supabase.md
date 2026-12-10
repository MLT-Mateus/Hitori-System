# 03 · Obter o projeto e preparar o Supabase

Os comandos seguintes pressupõem que o conteúdo desta pasta já esteja na raiz de um repositório privado autorizado. Use uma chave de deploy somente leitura no servidor. Execute como o usuário que fará o clone.

```sh
install -d -m 700 ~/.ssh
ssh-keygen -t ed25519 -f ~/.ssh/hitori-deploy -C hitori-servidor
cat ~/.ssh/hitori-deploy.pub
```

Cadastre **a chave pública** em Settings → Deploy keys do repositório no GitHub. Confira a impressão digital do host ao se conectar pela primeira vez. Substitua ORGANIZACAO e REPOSITORIO pelos valores do seu projeto. Se `Hitori-System` já for uma pasta vazia, o clone pode usar essa pasta como destino. Se já contiver o projeto, entre nela e pule o clone.

```sh
sudo install -d -o "$(id -un)" -g "$(id -gn)" /opt/Hitori-System
GIT_SSH_COMMAND="ssh -i $HOME/.ssh/hitori-deploy -o IdentitiesOnly=yes" \
  git clone git@github.com:ORGANIZACAO/REPOSITORIO.git /opt/Hitori-System
cd /opt/Hitori-System
git config core.sshCommand "ssh -i $HOME/.ssh/hitori-deploy -o IdentitiesOnly=yes"
sudo sh scripts/prepare.sh
```

O preparo baixa o diretório Docker do projeto oficial em revisão fixa, confere o commit, cria uma configuração local e gera chaves exclusivas. Espere a mensagem “Supabase preparado”. Reexecutar o preparo na instalação concluída preserva as chaves. Ele requer internet para GitHub e registros das imagens. Uma interrupção pode deixar uma área privada de preparo em `.runtime/preparo.*`; uma nova tentativa usa outro diretório.

O Compose oficial é a base. `compose.yaml` complementa essa base com site, migrações e HTTPS. Use `scripts/compose.sh` para que ambos sejam carregados com os caminhos e as variáveis corretos. [Revisão oficial utilizada](https://github.com/supabase/supabase/tree/d65dacdb74d173f73839c98c09d74ddcc88a6502/docker) · [Continuar para configuração](04-configuracao.md)
