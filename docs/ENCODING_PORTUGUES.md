# Codificação de Textos em Português (`server/data/` e `client/otclientv8/`)

Tanto o servidor (**OTX 3.7**) quanto a fonte padrão do client (**OTClientV8 / WebClient**: `client/otclientv8/data/fonts/verdana-11px-rounded_cp1252.otfont`) interpretam textos in-game usando **ISO-8859-1 / CP1252 (single-byte)** — **NÃO UTF-8**!

## Regras Obrigatórias

### 1. Arquivos do Servidor (`server/data/**/*.lua` e `*.xml`)
1. **Sempre salve em ISO-8859-1 (Latin-1)** sem BOM, mantendo a acentuação portuguesa real (`á à â ã é ê í ó ô õ ú ü ç º ª`).
2. **Nunca salve em UTF-8** (gera *mojibake* como `Ã§`, `Ã£`) e **nunca arranque/suprima os acentos** (ex.: transformar `"Você"` em `"Voc"` ou `"Caçador"` em `"Caador"` quando ferramentas ou scripts convertem caracteres inválidos).
3. Evite caracteres fora do ISO-8859-1 (travessão `—`, aspas curvas `“ ”`, emojis); substitua por `-` ou `"`.
4. Em `.xml`, mantenha `<?xml version="1.0" encoding="iso-8859-1"?>`.
5. Ao gravar via Python/scripts automatizados, **nunca** use strings sem acentos nem ferramentas UTF-8 puras diretamente: use escapes Unicode (`\u00e3`, `\u00e7`, `\u00ea`, etc.) gravando com `encoding="iso-8859-1", errors="strict"` e valide que `bytes >= 128` foram preservados.

### 2. Arquivos do Client (`client/otclientv8/modules/` e `data/locales/pt.lua`)
1. Como a fonte padrão do OTClientV8 usa mapa **CP1252 (`verdana-11px-rounded_cp1252`)**, arquivos `.lua`, `.otui` e `.otmod` do cliente com acentos **DEVEM** ser salvos em **ISO-8859-1 (Latin-1)** (mesmo padrão de `data/locales/pt.lua` e `game_hiddenpowers/hiddenpowers.lua`), **nunca em UTF-8**.
2. **ExtendedOpcode + JSON (`OpcodeJson` + `corelib/json.lua`):**
   - No servidor, `OpcodeJson.escape` converte bytes `>= 128` para `\u00xx`.
   - No client, `modules/corelib/json.lua` decodifica `\u00xx` para **UTF-8 multibyte**.
   - Por isso, todo módulo customizado que lê payloads via `json.decode` **DEVE** passar a tabela decodificada por `utf8ToLatin1(...)` (recursivamente) antes de exibir textos nos widgets!
   - Na direção Client → Server (`TextEdit`), `OpcodeJson.utf8ToLatin1` preserva tanto UTF-8 válido quanto bytes Latin-1 puros.

### 3. Website (`web_site/`)
- Páginas PHP, HTML, CSS e JS em `web_site/` continuam normalmente em **UTF-8**.

## Verificação Rápida (Executada também no CI `.github/workflows/pr-checks.yml`)

```powershell
python -c "
import os
roots = [r'c:\OTServer\OtServer\server\data', r'c:\OTServer\OtServer\client\otclientv8\modules']
exts = ('.lua', '.xml', '.otui', '.otmod')
for root in roots:
    for d, _, fs in os.walk(root):
        if 'default_configs' in d: continue
        for f in fs:
            if not f.endswith(exts): continue
            p = os.path.join(d, f)
            b = open(p, 'rb').read()
            if b'\xef\xbf\xbd' in b:
                print('CORROMPIDO (U+FFFD):', p)
            if any(x >= 128 for x in b):
                try:
                    s = b.decode('utf-8-sig')
                    if any(ord(c) >= 128 for c in s):
                        print('UTF-8 DETECTADO (converta para ISO-8859-1):', p)
                except UnicodeDecodeError:
                    pass
"
```
