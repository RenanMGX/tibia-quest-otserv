# Suporte

## Antes de pedir ajuda

- Leia o [README](../README.md).
- Execute `docker compose ps` e `docker compose logs`.
- Confirme que o `.env` foi criado a partir de `.env.example`.
- Nao publique senhas, tokens ou dumps do banco.

## Abrindo uma issue

Use os templates disponiveis em `.github/ISSUE_TEMPLATE` e informe:

- sistema operacional;
- versao do Docker e Docker Compose;
- commit ou versao do projeto;
- comportamento esperado e observado;
- passos para reproduzir;
- mensagens relevantes de log;
- configuracoes relacionadas, removendo qualquer segredo.

## Problemas comuns

- Banco nao inicia: verifique `docker compose logs otserver-db`.
- Game server nao responde: verifique `docker compose logs otserver-game`.
- Website nao responde: verifique `docker compose logs otserver-web`.
- Dados ausentes: confira `data/mysql` e faça restauracao de um backup valido.
- Credenciais incorretas: gere novamente o `.env` em ambiente local e reinicie os containers.

## Sobre vulnerabilidades

Nao use o canal de suporte publico para vulnerabilidades. Consulte [SECURITY.md](SECURITY.md).
