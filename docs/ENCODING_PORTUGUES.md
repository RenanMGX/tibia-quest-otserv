# Codificação de Textos em Português (`server/data/`)

O servidor (OTX 3.7) envia as strings de arquivos `.lua` e `.xml` como bytes brutos diretamente para o cliente do Tibia, que interpreta o texto em **ISO-8859-1 (Latin-1)** — **não em UTF-8**.

## Regras Obrigatórias

1. **Nunca salve arquivos `.lua` ou `.xml` de `server/data/` em UTF-8** quando houver acentos ou `ç` (isso gera *mojibake* no jogo, como `Ã§`, `Ã£`, `Ã¡`).
2. **Use apenas caracteres disponíveis em ISO-8859-1:**
   - Permitidos: `á à â ã é ê í ó ô õ ú ü ç Á À Â Ã É Ê Í Ó Ô Õ Ú Ü Ç º ª` etc.
   - Evite caracteres fora do Latin-1 (ex.: travessão `—` U+2014, aspas curvas `“ ”`, emojis); use `-` ou `"` no lugar.
3. **Em arquivos `.xml`**, mantenha o cabeçalho como `<?xml version="1.0" encoding="iso-8859-1"?>`.
4. **Cuidado ao editar arquivos Latin-1 com ferramentas de IA (`write_file` / `edit_file`):**
   - Ferramentas que assumem UTF-8 podem gravar bytes UTF-8 ou substituir acentos por `U+FFFD` (`\xef\xbf\xbd` / `ï¿½`).
   - Sempre que criar ou alterar textos acentuados em `server/data/`, grave/converta o arquivo explicitamente em Python com `encoding="iso-8859-1"` (usando escapes `\u00xx` se necessário) e valide que não há UTF-8 nem `\xef\xbf\xbd`.

## Verificação Rápida

Execute no terminal para garantir que nenhum arquivo em `server/` ficou em UTF-8 ou corrompido:

```powershell
python -c "
import os
for d, _, fs in os.walk(r'c:\OTServer\OtServer\server\data'):
    for f in fs:
        if not f.endswith(('.lua', '.xml')): continue
        p = os.path.join(d, f)
        b = open(p, 'rb').read()
        if b'\xef\xbf\xbd' in b:
            print('CORROMPIDO (U+FFFD):', p)
        if any(x >= 128 for x in b):
            try:
                s = b.decode('utf-8-sig')
                if any(ord(c) >= 128 for c in s):
                    print('UTF-8 DETECTADO:', p)
            except UnicodeDecodeError:
                pass
"
```

*(Observação: os arquivos do site em `web_site/` continuam normalmente em **UTF-8**.)*
