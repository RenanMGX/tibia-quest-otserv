# 📚 ÍNDICE DE DOCUMENTAÇÃO - PROTEÇÃO E CONFIGURAÇÃO DO SERVIDOR

## 🎯 Comece por aqui!

### Para entender rapidamente:
1. **[DB_PROTECTION_SUMMARY.md](./DB_PROTECTION_SUMMARY.md)** ⭐ COMECE AQUI
   - Resumo executivo de 3 minutos
   - O que foi feito
   - Checklist rápido

### Para usar o servidor:
2. **[DOCKER_COMPOSE_USAGE.md](./DOCKER_COMPOSE_USAGE.md)** ⭐ GUIA PRÁTICO
   - Como iniciar/parar o servidor
   - Passo a passo detalhado
   - Operações comuns
   - Comparação de opções

### Para entender a proteção:
3. **[DB_PROTECTION.md](./DB_PROTECTION.md)** 🛡️ DOCUMENTAÇÃO TÉCNICA
   - Como funciona a proteção
   - Testes de segurança
   - Proteção extra recomendada
   - Cenários de desastre

### Para ver exemplos práticos:
4. **[PRACTICAL_EXAMPLES.md](./PRACTICAL_EXAMPLES.md)** 📖 10 CENÁRIOS
   - Iniciar servidor
   - Parar para manutenção
   - Atualizar componentes
   - Restaurar backup
   - Troubleshooting
   - E mais...

---

## 📋 Estrutura de Documentação

```
C:\OTServer\OtServer\
│
├── 📄 .env (ALTERE AS SENHAS!)
│   ├── Bloco de Credenciais (linhas 1-16)
│   ├── Configurações de Servidor (linhas 18+)
│   └── Comentários indicando o que alterar
│
├── 🐳 docker-compose.yml
│   ├── Configuração padrão (tudo junto)
│   ├── Banco de dados protegido
│   └── Dados em ./data/mysql
│
├── 🐳 docker-compose.db.yml (NOVO)
│   ├── Banco separado
│   ├── Máxima proteção
│   └── Uso: docker-compose -f docker-compose.db.yml up -d
│
├── 📁 data/
│   └── 📁 mysql/
│       ├── .gitkeep (marca pasta importante)
│       └── [DADOS PROTEGIDOS AQUI]
│
└── 📚 DOCUMENTAÇÃO
    ├── DB_PROTECTION_SUMMARY.md (Resumo rápido)
    ├── DB_PROTECTION.md (Documentação técnica)
    ├── DOCKER_COMPOSE_USAGE.md (Guia prático)
    ├── PRACTICAL_EXAMPLES.md (10 exemplos)
    └── DOCUMENTACAO_INDEX.md (Este arquivo)
```

---

## 🚀 Roteiros Rápidos por Perfil

### 👤 "Sou iniciante"
1. Leia: [DB_PROTECTION_SUMMARY.md](./DB_PROTECTION_SUMMARY.md) (5 min)
2. Altere `.env` com suas senhas
3. Execute: `docker-compose up -d`
4. Faça backup: `backup-db.bat`
5. Pronto! Seus dados estão protegidos

### 🧑‍💻 "Sou desenvolvedor"
1. Entenda: [DB_PROTECTION.md](./DB_PROTECTION.md) (10 min)
2. Escolha: Opção A ou Opção B em [DOCKER_COMPOSE_USAGE.md](./DOCKER_COMPOSE_USAGE.md)
3. Configure `.env` com suas credenciais
4. Use exemplos de [PRACTICAL_EXAMPLES.md](./PRACTICAL_EXAMPLES.md) conforme necessário
5. Automatize backups (Cenário 6)

### 👨‍💼 "Sou administrador de servidor"
1. Revise: [DB_PROTECTION.md](./DB_PROTECTION.md) completamente
2. Implemente: docker-compose.db.yml (Opção B)
3. Configure: Backups automáticos (Cenário 6 de PRACTICAL_EXAMPLES.md)
4. Teste: Restauração de backup (Cenário 5)
5. Monitore: Logs regularmente

### 🆘 "Deu erro"
1. Vá para: [PRACTICAL_EXAMPLES.md](./PRACTICAL_EXAMPLES.md) → Cenário 9
2. Ou consulte os logs:
   ```bash
   docker logs otserver-db -f
   docker logs otserver-game -f
   docker logs otserver-web -f
   ```

---

## ✅ Checklist de Configuração

- [ ] Li [DB_PROTECTION_SUMMARY.md](./DB_PROTECTION_SUMMARY.md)
- [ ] Alterei as senhas em `.env`
  - `MYSQL_ROOT_PASSWORD=`
  - `MYSQL_PASSWORD=`
  - `GAME_OWNER_EMAIL=`
  - `GAME_OWNER_NAME=`
- [ ] Executei `docker-compose up -d`
- [ ] Executei `docker ps` e vi 3 containers rodando
- [ ] Executei `backup-db.bat` e criei primeiro backup
- [ ] Testei parar com `docker-compose down` e verificar que dados permanecem
- [ ] Testei reiniciar com `docker-compose up -d`

---

## 🛡️ Proteção Garantida

### O que está protegido:
- ✅ Dados em `./data/mysql` (pasta do host)
- ✅ Protegido contra `docker-compose down -v`
- ✅ Protegido contra deleção de container
- ✅ Protegido contra rebuild de imagem
- ✅ Protegido contra reinicialização do Docker

### Como recuperar (se necessário):
```bash
# 1. Parar tudo
docker-compose down -v

# 2. Dados AINDA ESTÃO EM ./data/mysql! ✅
dir data\mysql

# 3. Reiniciar recupera tudo
docker-compose up -d
```

---

## 🔧 Configurações Importantes

### No `.env`:
```env
# EDITE ESTAS LINHAS:
MYSQL_ROOT_PASSWORD=deluxe50          # ⚠️ ALTERE
MYSQL_PASSWORD=deluxe50               # ⚠️ ALTERE
GAME_OWNER_EMAIL=                     # ⚠️ PREENCHA
GAME_OWNER_NAME=RenanMGX             # ⚠️ ALTERE
```

### Na inicialização:
```bash
# Opção A (Simples)
docker-compose up -d

# Opção B (Mais seguro) - RECOMENDADO
docker-compose -f docker-compose.db.yml up -d
docker-compose up -d otserver-game otserver-web
```

### No dia a dia:
```bash
# Fazer backup
backup-db.bat

# Parar servidor
docker-compose down

# Ver logs
docker logs otserver-game -f
```

---

## 📞 FAQ - Perguntas Frequentes

**P: Meus dados estão seguros contra `docker-compose down -v`?**
R: Sim! Estão em `./data/mysql` (pasta do host). Leia [DB_PROTECTION.md](./DB_PROTECTION.md)

**P: Como fazer backup?**
R: Execute `backup-db.bat`. Veja Cenário 6 em [PRACTICAL_EXAMPLES.md](./PRACTICAL_EXAMPLES.md)

**P: Como restaurar backup?**
R: Veja Cenário 5 em [PRACTICAL_EXAMPLES.md](./PRACTICAL_EXAMPLES.md) - Passo a passo completo

**P: Qual é a diferença entre Opção A e B?**
R: Veja [DOCKER_COMPOSE_USAGE.md](./DOCKER_COMPOSE_USAGE.md) → Comparação

**P: Algo deu erro, como corrigir?**
R: Veja Cenário 9 (Troubleshooting) em [PRACTICAL_EXAMPLES.md](./PRACTICAL_EXAMPLES.md)

**P: Como automatizar backups?**
R: Veja Cenário 6 em [PRACTICAL_EXAMPLES.md](./PRACTICAL_EXAMPLES.md)

---

## 🎓 Conceitos Importantes

### Bind Mount
```yaml
volumes:
  - ./data/mysql:/var/lib/mysql
```
- Pasta do seu PC ligada ao container
- Dados PERSISTEM mesmo deletando container
- Visível em Windows Explorer
- **Protege contra perda de dados** ✅

### Docker Named Volume
```yaml
volumes:
  otserver-game-logs:
    driver: local
```
- Gerenciado pelo Docker
- Deletado com `docker-compose down -v`
- Invisível para o usuário
- Usado para logs (podem ser deletados)

---

## 🚀 Próximos Passos Recomendados

1. **Hoje:**
   - [ ] Leia [DB_PROTECTION_SUMMARY.md](./DB_PROTECTION_SUMMARY.md)
   - [ ] Altere `.env` com suas senhas
   - [ ] Execute `docker-compose up -d`

2. **Amanhã:**
   - [ ] Leia [DOCKER_COMPOSE_USAGE.md](./DOCKER_COMPOSE_USAGE.md)
   - [ ] Teste parar e reiniciar servidor
   - [ ] Faça backup com `backup-db.bat`

3. **Esta semana:**
   - [ ] Leia [DB_PROTECTION.md](./DB_PROTECTION.md) completo
   - [ ] Configure backups automáticos (Cenário 6)
   - [ ] Teste restauração de backup (Cenário 5)

4. **Daqui para frente:**
   - [ ] Consulte [PRACTICAL_EXAMPLES.md](./PRACTICAL_EXAMPLES.md) conforme necessário
   - [ ] Faça backup regularmente
   - [ ] Teste restauração periodicamente

---

## 📞 Suporte

Se tiver problemas:

1. Procure em [PRACTICAL_EXAMPLES.md](./PRACTICAL_EXAMPLES.md) - Cenário 9 (Troubleshooting)
2. Veja logs: `docker logs otserver-db -f`
3. Consulte [DB_PROTECTION.md](./DB_PROTECTION.md) - Seção "Desastres"
4. Restaure backup (Cenário 5)

---

## 📊 Resumo da Implementação

| Item | Status | Documento |
|------|--------|-----------|
| .env centralizado | ✅ Pronto | .env |
| Senhas em um bloco | ✅ Pronto | .env (linhas 1-16) |
| Dados protegidos | ✅ Pronto | docker-compose.yml |
| Banco separado (opcional) | ✅ Pronto | docker-compose.db.yml |
| Documentação | ✅ Pronta | 4 arquivos |
| Exemplos práticos | ✅ Pronto | PRACTICAL_EXAMPLES.md |
| Backup script | ✅ Pronto | backup-db.bat |

---

**🎉 Configuração completa!**
**🛡️ Seus dados estão protegidos!**
**📖 Comece lendo [DB_PROTECTION_SUMMARY.md](./DB_PROTECTION_SUMMARY.md)**
