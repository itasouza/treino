# ODelphi: desenho e versão 1

App desktop VCL (RAD Studio 12 Athens) para conversar com a IA, pedir projetos, códigos e tirar dúvidas. A interface não mostra a marca da IA: o nome exibido vem do `config.ini`.

## Tela (uma só, frmChat)

```
+------------------------------------------------------------------+
| [Nova conversa] [Abrir...] [Salvar...] [Exportar .md] [Config.]  |
+----------------------------------------------+-------------------+
|  reChat (TRichEdit, só leitura)              | Blocos de código  |
|  Você: ...                                   | 1. uCliente.pas   |
|  Assistente: texto formatado                 | 2. uCliente.dfm   |
|  [Código 1: uCliente.pas]                    | 3. Projeto.dpr    |
|  unit uCliente; ... (Consolas, azul)         |                   |
|                                              | [Copiar código]   |
|                                              | [Salvar arquivo]  |
|                                              | [Salvar todos]    |
+----------------------------------------------+-------------------+
|  mmoPergunta (Ctrl+Enter envia)                        [Enviar]  |
+------------------------------------------------------------------+
| Pensando... 12 s | Última: tokens       | Sessão: tokens         |
+------------------------------------------------------------------+
```

## Units

| Unit | Papel |
|---|---|
| `uConfig.pas` | Lê `config.ini` e `sistema.txt` da mesma pasta do `ODelphi.exe`; cria os dois na primeira execução. Chave da API: variável `ODELPHI_API_KEY`, depois `ANTHROPIC_API_KEY`, depois o ini. |
| `uIAClient.pas` | `TConversa` (histórico em `TJSONArray`) e `TClienteIA` (POST com `THTTPClient`, monta o JSON, trata erros e recusas). |
| `uMarkdownView.pas` | Escreve a resposta no `TRichEdit` (títulos, listas, código em Consolas) e separa cada bloco ```` ``` ```` com nome de arquivo sugerido. |
| `uChatForm.pas/.dfm` | A tela. A chamada roda em thread separada (`TThread.CreateAnonymousThread`), então a janela não trava. |

## Decisões (e alternativas)

1. **Sem streaming na v1.** A resposta aparece inteira quando termina, com um contador "Pensando... N s". Alternativa para a v2: streaming (o texto vai aparecendo e o limite de tamanho sobe de 16 mil para 64 mil tokens). É mais código, por isso ficou para depois de a v1 compilar.
2. **Exibição em TRichEdit**, 100% VCL. Alternativa: `TEdgeBrowser` com HTML (visual mais bonito, realce de sintaxe), mas exige o runtime WebView2 e a DLL `WebView2Loader.dll` junto do exe.
3. **Histórico guardado como a API devolve** (não só o texto). O modelo atual devolve blocos internos de raciocínio que precisam voltar intactos nas próximas mensagens; guardar só o texto quebraria conversas longas.
4. **Nome dos arquivos gerados**: o prompt de sistema pede uma linha `Arquivo: Nome.ext` antes de cada bloco. Se não vier, o app deduz por `unit X;` (X.pas), `program X;` (X.dpr) e `object ...: T...` (DFM com o nome da última unit).
5. **Configuração fora do código**, recarregada a cada envio: dá para trocar modelo, esforço e persona sem recompilar.
6. **Fallback automático ligado**: se o filtro de segurança do serviço recusar um pedido por engano, a API tenta outro modelo sozinha. Desliga com `UsarFallback=0`.
7. **Cache automático do histórico** ligado: conversas longas ficam bem mais baratas (o status mostra quantos tokens vieram do cache).

## Como montar no RAD Studio 12

1. Copie para uma pasta (`C:\ODelphi`): `ODelphi.dpr`, `uConfig.pas`, `uIAClient.pas`, `uMarkdownView.pas`, `uChatForm.pas`, `uChatForm.dfm`.
2. No IDE: **File > Open Project**, escolha `ODelphi.dpr`. O IDE cria o `.dproj` e o `.res`.
3. O `ODelphi.dproj` deste projeto não define pasta de saída, então o Delphi gera o `ODelphi.exe` direto em `C:\ODelphi`, junto com o `config.ini` e o `sistema.txt`.
4. **Project > Build**. Não tenho compilador Delphi aqui, então se aparecer erro, cole a lista de erros (Messages) na conversa que eu corrijo.
5. Na primeira execução, o app pede a chave da API (ou defina antes a variável de ambiente `ODELPHI_API_KEY`, que é o jeito mais seguro, e reinicie o IDE).

## Configuração (mesma pasta do `ODelphi.exe`)

O botão **Configurações** abre essa pasta. Mudanças valem no próximo envio.

`config.ini`:

```ini
[API]
Url=https://api.anthropic.com/v1/messages
Modelo=claude-opus-5-5
MaxTokens=16000
; low | medium | high | xhigh | max  (mais alto = respostas mais cuidadosas, mais lentas e caras)
Esforco=high
UsarFallback=1
TimeoutSegundos=600
; deixe vazio se usar a variável de ambiente ODELPHI_API_KEY
Chave=

[App]
NomeAssistente=ODelphi
```

`sistema.txt`: a persona (dev sênior Delphi, responde em português, um arquivo por bloco, só componentes nativos). Edite à vontade.

Modelos: `claude-opus-5-5` (padrão, melhor para projetos), `claude-sonnet-5-5` (mais barato e rápido), `claude-haiku-5-5` (bem mais barato, para dúvidas simples; com ele use `UsarFallback=0`). Preço do Opus 5.5: US$ 4 por milhão de tokens de entrada e US$ 20 por milhão de saída.

## Observações

- A chave no `config.ini` fica em texto puro. Prefira a variável de ambiente.
- A interface esconde a marca, mas a comunicação vai para `api.anthropic.com`. E se alguém perguntar diretamente ao assistente qual IA ele é, ele pode responder com sinceridade.
- Se uma resposta for cortada pelo limite, o app avisa; peça "continue" ou aumente `MaxTokens`.

## Próximos passos sugeridos

- v2: streaming (texto aparecendo em tempo real) e botão Cancelar.
- Anexar arquivos `.pas`/`.dfm` do projeto na pergunta (para pedir revisão ou correção).
- Realce de sintaxe Pascal no código exibido.
- Lista de conversas salvas na lateral.

## Dados embutidos no exe (2026-12-10)

Para usar só o `ODelphi.exe`, sem pedir nada, a configuração, a persona e a chave (embaralhada) ficam como constantes na unit `uDadosEmbutidos.pas`, compilada junto com o exe.

- Se houver `config.ini` ou `sistema.txt` ao lado do exe, eles valem no lugar do embutido (cada valor presente no ini substitui o embutido; `Chave=` vazia usa a embutida).
- Ordem da chave: variável `ODELPHI_API_KEY`, `ANTHROPIC_API_KEY`, `config.ini` ao lado (se preenchida), chave embutida.
- Para mudar o que vai embutido (ex.: trocar a chave): edite `config.ini` e `sistema.txt` na pasta do exe, rode `ODelphi.exe /gerardados` (regrava a `uDadosEmbutidos.pas`) e faça o Build.
- A chave embaralhada não é criptografia: quem tiver o exe consegue extraí-la. Só distribua para quem confia.
