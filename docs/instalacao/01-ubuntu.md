# 01 · Conferir o servidor

Abra uma sessão SSH com o usuário de administração. Se já tem o Ubuntu funcionando, comece identificando o sistema.

```sh
cat /etc/os-release
dpkg --print-architecture
nproc
free -h
df -h /
sudo ss -lntp
```

Confira `ID=ubuntu` e `VERSION_CODENAME`. Este guia cobre `noble` (24.04 LTS) e `resolute` (26.04 LTS). Para outra versão, confirme o suporte oficial do Docker antes de escolher seu repositório APT. Para Nova instalação, use Ubuntu Server de 64 bits para a arquitetura da máquina, habilite OpenSSH durante a instalação, crie um usuário com sudo e confirme que consegue entrar via SSH.

Para o conjunto oficial do Supabase, o mínimo publicado é 2 núcleos, 4 GB de RAM e SSD de 40 GB. A recomendação é 4 núcleos, 8 GB de RAM e SSD de 80 GB ou mais. Dimensione espaço adicional para vídeos, imagens Docker e compilação do site. O backup precisa de espaço fora do servidor. [Requisitos do Supabase](https://supabase.com/docs/guides/self-hosting/docker)

```sh
sudo apt-get update
sudo apt-get install -y ca-certificates curl git openssl openssh-client dnsutils nano
git --version
openssl version
```

No firewall do provedor, mantenha acesso SSH na porta que já utiliza e libere TCP 80 e 443 para o proxy. Se o servidor está em rede doméstica, o roteador precisa encaminhar essas duas portas ao Ubuntu e o IP precisa ser publicamente alcançável. Confira se outro serviço já ocupa as portas. [Continuar para o Docker](02-docker.md)
