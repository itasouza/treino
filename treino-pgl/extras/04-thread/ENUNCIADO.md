# Parte 4 — Thread sem travar a tela

**Pedido típico:** "Consulte uma lista de CEPs no ViaCEP e mostre o resultado. A tela não pode travar, deve ter barra de progresso e um botão para cancelar."

## O que o avaliador observa
1. A consulta roda **fora da thread principal** (`TThread`).
2. **Nenhum componente visual é tocado dentro da thread**: tudo que mexe na tela passa por `Synchronize` ou `Queue`.
3. O **cancelamento** é cooperativo: o botão chama `Terminate`, e a thread confere `Terminated` a cada volta do laço.
4. Erro num CEP **não derruba** os outros: trata a exceção dentro do laço.
5. Ao fechar a tela no meio do processo, a thread é encerrada sem travar e sem vazar memória.
6. **Armadilha clássica:** método anônimo passado ao `Queue` captura a **variável**, não o valor. Se ele usar o `I` do laço direto, quando a tela atualizar o `I` já mudou. A solução passa os valores por parâmetro (`Notificar`).

## Perguntas que podem vir
- **`Synchronize` × `Queue`?** `Synchronize` espera a tela atualizar antes de continuar; `Queue` só agenda a atualização e segue. Para atualizar uma barra de progresso, `Queue` é mais rápido.
- **Por que não atualizar o `ProgressBar` direto na thread?** A VCL não é thread-safe: só a thread principal pode mexer em componentes visuais.
- **E `TTask` (`System.Threading`)?** É a forma moderna e mais curta (existe desde o XE7, então está no Seattle). A classe `TThread` mostra melhor que você entende o ciclo de vida, por isso é o que mais pedem.

Solução em `frmThreadCEP.pas` (usa a `uViaCep.pas` da pasta `delphi`).
