# Contribuindo

Obrigado por considerar contribuir com o OTServer.

## Antes de comecar

- Procure issues existentes antes de abrir uma nova.
- Use uma issue para mudancas amplas ou incompatibilidades.
- Nao faca commits de `.env`, banco de dados, logs, backups, cache ou credenciais.
- Preserve a compatibilidade com Docker Compose e com os ambientes Windows/Linux descritos no README.

## Fluxo recomendado

```bash
git checkout -b feature/minha-mudanca
# Edite e valide os arquivos.
git add <arquivos>
git commit -m "feat: descreva a mudanca"
git push origin feature/minha-mudanca
```

Abra um Pull Request com:

- o motivo da mudanca;
- o comportamento antes e depois;
- como testar;
- impactos em banco, configuracao ou Docker;
- screenshots, quando a interface mudar.

## Validacoes

Antes de enviar:

```bash
docker compose config
docker compose ps
```

Quando houver mudancas no website, reinicie ou reconstrua o container e teste as paginas afetadas. Para mudancas no servidor de jogo, valide os logs e a inicializacao do container.

Para mudancas no banco, forneca migrations ou scripts reproduziveis e nunca inclua dados reais.

## Convencoes

- Comentarios devem explicar regras nao obvias, nao repetir o codigo.
- Preserve nomes de variaveis, scripts e portas existentes.
- Prefira placeholders seguros em exemplos.
- Evite remover dados por scripts ou comandos destrutivos sem confirmacao clara.
- Use commits pequenos e objetivamente descritos.
