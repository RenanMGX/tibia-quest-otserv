# Configuracao do Mercado Pago

Este guia explica a configuracao manual necessaria para ativar PIX, cartao e boleto no site.

## 1. Criar ou acessar a conta Mercado Pago

1. Acesse o painel do Mercado Pago.
2. Entre em **Sua conta**.
3. Confirme nome, CPF/CNPJ, telefone, e-mail e dados bancarios.
4. Para receber dinheiro real, conclua a verificacao da conta.
5. Use primeiro o ambiente de testes e credenciais de teste.

## 2. Criar uma aplicacao

1. Acesse a area de desenvolvedores do Mercado Pago.
2. Selecione **Criar aplicacao**.
3. Informe um nome como `OTServer Payments`.
4. Escolha o produto de pagamentos online.
5. Selecione a integracao por Checkout Pro ou API de pagamentos.
6. Salve o Application ID mostrado pelo painel.

Esta integracao usa a API oficial atual de Orders para Checkout Pro. Ela cria uma order por meio de `POST /v1/orders`, recebe um `checkout_url` e reconcilia o pagamento aprovado por webhook e pelo worker.

## 3. Obter o Access Token

1. Abra sua aplicacao no painel de desenvolvedores.
2. Entre em **Credenciais**.
3. Copie o **Access Token de teste** para testes.
4. Quando estiver pronto para vender, copie o **Access Token de producao**.
5. Nunca coloque o token no HTML, JavaScript ou logs publicos.
6. Coloque o token somente no `.env`:

```env
MERCADOPAGO_ENABLED=true
MERCADOPAGO_ACCESS_TOKEN=seu_access_token
MERCADOPAGO_ENVIRONMENT=test
```

Use `MERCADOPAGO_ENVIRONMENT=production` somente depois de testar a integracao com sucesso.
Em producao, a integracao exige HTTPS, Access Token, Webhook Secret e `MERCADOPAGO_ENABLED=true`.

## 4. Configurar a URL publica

O Mercado Pago precisa acessar o webhook pela Internet. Em localhost, o webhook nao sera acessivel diretamente.

Configure o dominio publico sem barra no final:

```env
MERCADOPAGO_PUBLIC_URL=https://pagamentos.seudominio.com
```

Ou use `GAME_URL` como URL publica quando a publicacao ja estiver configurada.

Se estiver em desenvolvimento local, use uma ferramenta de tunnel HTTPS e configure a URL gerada no `.env`. O tunnel precisa continuar aberto enquanto houver testes.

## 5. Criar o webhook

1. Abra sua aplicacao no painel de desenvolvedores.
2. Entre em **Webhooks**.
3. Adicione a URL:

```text
https://seu-dominio.com/mercadopago_webhook.php
```

4. Marque pelo menos o evento de pagamentos.
5. Gere ou copie o **Webhook Secret** informado pelo painel.
6. Adicione no `.env`:

```env
MERCADOPAGO_WEBHOOK_SECRET=seu_webhook_secret
```

O sistema valida a assinatura `x-signature` quando o segredo estiver preenchido.

## 6. Aplicar a configuracao nos containers

Na raiz do projeto, execute:

```bat
docker compose up -d --build
```

Depois confira os containers:

```bat
docker compose ps
```

O container `otserver-payment-worker` deve estar ativo. Consulte os logs com:

```bat
docker compose logs -f otserver-payment-worker
```

## 7. Criar pagamento de teste

1. Ative o modo teste no `.env`.
2. Entre no site com uma conta existente.
3. Abra **Buy Points**.
4. Escolha **Mercado Pago**.
5. Selecione um pacote.
6. O site deve redirecionar para o Checkout Mercado Pago.
7. Conclua o pagamento usando a conta ou os dados de teste fornecidos pelo painel.
8. Aguarde o webhook ou observe o worker reconciliar o pedido.
9. Confirme que os Premium Points apareceram em `accounts.premium_points`.

## 8. Testar repeticao

O mesmo pagamento pode enviar o webhook mais de uma vez. Isso nao deve adicionar pontos duas vezes.

Para validar:

1. Encontre o pedido na tabela `mercadopago_orders`.
2. Confirme que o campo `credited_at` foi preenchido somente uma vez.
3. Reenvie o webhook pelo painel ou espere uma nova notificacao.
4. Confira que o saldo nao mudou depois da repeticao.

## 9. Trocar para producao

1. Confirme a conta no Mercado Pago.
2. Cadastre e teste os dados bancarios.
3. Gere o Access Token de producao.
4. Atualize o `.env`:

```env
MERCADOPAGO_ACCESS_TOKEN=token_de_producao
MERCADOPAGO_ENVIRONMENT=production
MERCADOPAGO_PUBLIC_URL=https://pagamentos.seudominio.com
MERCADOPAGO_WEBHOOK_SECRET=secret_de_producao
MERCADOPAGO_ENABLED=true
```

5. Recrie os containers:

```bat
docker compose up -d --build
```

6. Realize uma compra real pequena.
7. Valide a entrega e a tabela de pedidos.
8. Depois, monitore os logs e os pagamentos no painel.

## 10. Consultas uteis

Consultar pedidos recentes:

```sql
SELECT id, external_reference, account_id, points, amount_cents, status,
       payment_id, created_at, credited_at
FROM mercadopago_orders
ORDER BY id DESC
LIMIT 50;
```

Procurar uma conta:

```sql
SELECT id, name, premium_points
FROM accounts
WHERE id = 123;
```

Procurar inconsistencias aprovadas sem credito:

```sql
SELECT *
FROM mercadopago_orders
WHERE status = 'approved'
  AND credited_at IS NULL;
```
