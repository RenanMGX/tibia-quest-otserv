# Seguranca

## Reportando vulnerabilidades

Nao publique vulnerabilidades ou credenciais em issues publicas.

Use o recurso **Private vulnerability reporting** do GitHub neste repositorio, se estiver habilitado. Caso nao esteja disponivel, abra uma issue marcada como solicitação de contato seguro, sem incluir detalhes exploraveis, dados pessoais, senhas ou dumps de banco.

Inclua, quando seguro:

- versao ou commit afetado;
- componente afetado;
- passos reproduziveis;
- impacto esperado;
- dados de ambiente relevantes sem credenciais.

## Versoes suportadas

Este projeto oferece suporte principal ao branch padrao. Correcoes em branches ou releases antigos sao tratadas conforme disponibilidade e necessidade.

## Divulgacao responsavel

O mantenedor ira confirmar o recebimento, avaliar o impacto e propor uma correcao. Evite testes contra sistemas de terceiros, dados reais ou interrupcao de servicos.

## Boas praticas de deploy

- Gere credenciais fortes com `scripts/init-env.ps1` ou por outro gerador seguro.
- Nunca exponha MySQL e portas administrativas sem controle de rede.
- Restrinja acesso ao `.env`, backups e pasta `data/mysql`.
- Atualize imagens base e dependencias regularmente.
- Rode o servidor com privilegios minimos.
- Mantenha backups externos e teste restauracoes.
