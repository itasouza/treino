# Parte 5 — Regra de status, filtros na tela e testes unitários

São os três itens que um teste **gerado por IA** costuma pedir e que faltavam no kit.

## 1. Regra de transição de status (`delphi\uStatusEntrega.pas`)

```
POSTADO → EM_TRANSITO → SAIU_PARA_ENTREGA → ENTREGUE (final)
                 ↘            ↘
                  OCORRENCIA ──→ SAIU_PARA_ENTREGA
```

- **Exercício:** escreva `PodeMudar(De, Para)` e `ProximaSituacao(Atual, out Proxima)` usando um `enum` (`TSituacao`) e `case`. Depois compare com a solução.
- **Por que `enum` e não string solta?** O compilador avisa se você digitar errado, e o `case` obriga a pensar em todos os estados. O texto (`'EM_TRANSITO'`) fica num lugar só: a constante `NOMES_SITUACAO`.
- **Na tela:** o botão **Avançar status** da `delphi-vcl` usa essa regra. Não tem como pular etapa nem mexer numa entrega já entregue.

## 2. Filtros na tela (`delphi-vcl`)

A tela principal ganhou filtro por **cliente**, **situação** e **só atrasadas**.

- **Como foi feito** (`TDM.FiltrarEntregas`): o SQL começa com `WHERE 1 = 1` e cada filtro preenchido acrescenta um `AND`, **sempre com parâmetro**. Assim não existe SQL injection, e quem lê entende na hora o que entra na consulta.
- **Exercício:** acrescente um filtro por **UF** (combo com as UFs). Você mexe em três lugares: a tela, o `FiltrarEntregas` e a chamada no botão Filtrar.

## 3. Testes unitários com DUnitX (`TestesRegras.dpr`)

Nove testes das regras de frete e de status. Rodam sem banco e sem internet.

- **Para rodar:** abra o `TestesRegras.dpr` e aperte F9. O DUnitX vem instalado com o RAD Studio (e já vinha no 10 Seattle).
- **Exercício:** escreva um teste novo, por exemplo `NaoPodeVoltarDeEntregueParaOcorrencia`, rode e veja passar.
- **O que falar na entrevista:** "Separei a regra de negócio da tela justamente para poder testá-la sozinha. Se alguém mudar a regra de frete, o teste avisa antes de chegar ao usuário."

Se o `TestesRegras.dpr` não encontrar as units do DUnitX, vá em **Project → Options → Delphi Compiler → Search path** e acrescente `$(BDS)\source\DUnitX`.
