# 05 · Apontar os domínios e habilitar HTTPS

No painel DNS responsável por `hitori.agency`, que pode ser a Hostinger, adicione registros A para os nomes abaixo com o IPv4 público do Ubuntu. Cadastre AAAA apenas se a mesma máquina receber tráfego IPv6 nas portas 80 e 443. Preserve o domínio principal e seus registros de e-mail.

| Nome na zona | Destino no proxy |
|---|---|
| `portfolio` | Site, login e painel |
| `portfolio-api` | Rotas públicas permitidas de Auth, REST e Storage |
| `ana-silva` | Opcional. Página pública da cliente com esse nome |

```sh
dig +short A portfolio.hitori.agency
dig +short A portfolio-api.hitori.agency
dig +short AAAA portfolio.hitori.agency
```

Caddy solicita e renova certificados quando os nomes resolvem e o servidor recebe tráfego público nas portas exigidas. Mantenha os volumes do proxy. A configuração não precisa de certificado curinga ou credencial da Hostinger.

Para um cliente, publique primeiro o nome da página no painel e teste `https://portfolio.hitori.agency/ana-silva`. Adicione o DNS e só então habilite o arquivo do cliente. O Caddy lê apenas os arquivos com extensão `.caddy`. Para outro nome, substitua tanto o host quanto o caminho no arquivo.

```sh
cd /opt/Hitori-System
cp -n infra/caddy/clientes/ana-silva.example infra/caddy/clientes/ana-silva.caddy
# Depois de subir o sistema pelo guia 06:
sudo sh scripts/compose.sh exec proxy caddy validate --config /etc/caddy/Caddyfile
sudo sh scripts/compose.sh exec proxy caddy reload --config /etc/caddy/Caddyfile
curl -fsS https://ana-silva.hitori.agency/ -o /dev/null
```

Ao renomear a página, revise o mapeamento e o registro DNS. Antes de habilitar um host, confirme sua disponibilidade com o administrador da zona. [Continuar para a primeira subida](06-iniciar.md)
