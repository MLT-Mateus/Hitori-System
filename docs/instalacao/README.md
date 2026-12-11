# Instalar o Hitori-System do zero

Siga os guias em ordem. O endereço de exemplo é `portfolio.hitori.agency` e a API usa `portfolio-api.hitori.agency`. Substitua ambos se a grafia aprovada for outra.

1. [Conferir Ubuntu, capacidade e rede](01-ubuntu.md)
2. [Instalar Docker Engine, Buildx e Compose](02-docker.md)
3. [Obter o repositório privado e preparar o Supabase](03-repositorio-supabase.md)
4. [Configurar autenticação, SMTP e persistência](04-configuracao.md)
5. [Configurar DNS, HTTPS e os subdomínios de clientes](05-dominios.md)
6. [Construir, subir e testar o sistema](06-iniciar.md)
7. [Operar, fazer backup, restaurar e atualizar](07-operacao.md)

## Versões de referência

| Camada | Seleção do projeto | Como é instalada |
|---|---|---|
| Host | Ubuntu Server LTS 24.04 ou 26.04 de 64 bits. O operador verifica a versão real. | Guia 01 |
| Docker Engine, CLI, Buildx e containerd | Pacotes estáveis do repositório oficial para o codinome do Ubuntu. Registre as versões instaladas. | Guia 02 |
| Compose | Plugin com suporte a `!override` (2.24.4 ou superior). Modelo conferido no Compose 5.8.1. | Guia 02 |
| Supabase | Pacote self-hosted 0.8.6 no commit `d65dacdb74d173f73839c98c09d74ddcc88a6502`. Inclui `supabase/postgres:17.6.1.136`. | Guia 03 |
| Aplicação | Node 24.22.3 em Debian Bookworm, Next 16.5.1, dependências no lockfile | Imagem construída no guia 06 |
| HTTPS | Caddy 2.11.9, estado dos certificados em volume | Compose no guia 06 |

Node, PostgreSQL e Caddy rodam em contêineres. O preparo inicial de chaves utiliza o gerador oficial da revisão do Supabase, que pode baixar uma imagem auxiliar de Node. Uma atualização de versão exige nova validação. [Docker no Ubuntu](https://docs.docker.com/engine/install/ubuntu/) · [Merge no Compose](https://docs.docker.com/reference/compose-file/merge/) · [Supabase auto-hospedado](https://supabase.com/docs/guides/self-hosting/docker)


## Produto e configuração complementar

Consulte [o guia do produto](../produto.md) para chave de servidor, catálogo interno, mídias externas, políticas de arquivos, subdomínios e validação da versão completa.

