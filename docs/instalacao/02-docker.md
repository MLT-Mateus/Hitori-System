# 02 · Instalar Docker Engine e Compose

No Ubuntu recém-instalado, cadastre a chave e o repositório APT do Docker. Execute o bloco na mesma sessão. Ele usa o codinome e a arquitetura que o sistema informa.

```sh
. /etc/os-release
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
printf 'Types: deb\nURIs: https://download.docker.com/linux/ubuntu\nSuites: %s\nComponents: stable\nArchitectures: %s\nSigned-By: /etc/apt/keyrings/docker.asc\n' \
  "$VERSION_CODENAME" "$(dpkg --print-architecture)" | sudo tee /etc/apt/sources.list.d/docker.sources >/dev/null
sudo apt-get update
apt-cache policy docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo systemctl enable --now docker
sudo docker version
sudo docker compose version
sudo docker buildx version
sudo docker run --rm hello-world
```

O teste deve mostrar a mensagem de sucesso e o cliente deve alcançar o daemon. O comando usado por este projeto é `docker compose`. Para repetir a instalação de outro servidor, consulte `apt-cache madison docker-ce docker-ce-cli docker-compose-plugin`, selecione versões disponíveis para o codinome e use `pacote=versão` no comando de instalação. Engine e CLI devem usar a mesma versão empacotada. Registre as versões efetivas com `dpkg-query -W docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin`.

Se houver pacotes Docker de outra origem ou cargas existentes, faça o inventário antes de substituí-los. Este procedimento presume uma instalação nova. [Instalação oficial](https://docs.docker.com/engine/install/ubuntu/) · [Continuar para o repositório](03-repositorio-supabase.md)
