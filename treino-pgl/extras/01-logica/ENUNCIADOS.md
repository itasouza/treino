# Parte 1 — Lógica de programação

Faça cada exercício **sem olhar a solução** (`uLogica.pas`). Meta: 10 a 15 minutos cada.
Escreva as funções numa unit e teste chamando pelo programa de console `TesteLogica.dpr`.

## 1. Validar CPF
`function CPFValido(const ACPF: string): Boolean;`
- Aceite com ou sem máscara (`111.444.777-35` ou `11144477735`).
- CPF com todos os dígitos iguais (`111.111.111-11`) é inválido.
- Cálculo do 1º dígito: multiplique os 9 primeiros dígitos por 10, 9, 8 ... 2; some; `resto := soma mod 11`; dígito = 0 se resto < 2, senão `11 - resto`.
- 2º dígito: o mesmo com os 10 primeiros dígitos e pesos 11, 10 ... 2.
- Teste: `111.444.777-35` → True · `111.444.777-36` → False.

## 2. Validar CNPJ (inclusive o novo CNPJ alfanumérico)
`function CNPJValido(const ACNPJ: string): Boolean;`
- Pesos do 1º dígito: 5 4 3 2 9 8 7 6 5 4 3 2. Do 2º: 6 5 4 3 2 9 8 7 6 5 4 3 2.
- Mesma regra do resto: < 2 → 0, senão 11 − resto.
- **Bônus (diferencial):** desde julho de 2026 a Receita emite CNPJ com letras nas 12 primeiras posições. A regra é a mesma, mas o valor de cada caractere é `Ord(caractere) - 48` (assim `'0'`..`'9'` continuam valendo 0..9 e `'A'` vale 17). Os 2 dígitos verificadores continuam numéricos.
- Teste: `11.222.333/0001-81` → True · `12.ABC.345/01DE-35` → True · `11.222.333/0001-80` → False.

## 3. Validar código de rastreio (padrão internacional S10, usado pelos Correios)
`function RastreioValido(const ACodigo: string): Boolean;`
- Formato: 2 letras + 8 números + 1 dígito verificador + 2 letras. Ex.: `AA473124829GB`.
- Pesos dos 8 números: 8 6 4 2 3 5 9 7. `resto := soma mod 11`.
- Dígito: resto 0 → **5**; resto 1 → **0**; senão `11 - resto`.
- Teste: `AA473124829GB` → True · `PG123456785BR` → True · `AA473124828GB` → False.

## 4. Palíndromo
`function EhPalindromo(const ATexto: string): Boolean;` — ignore espaços e maiúsculas/minúsculas.
Teste: `'Ame a ema'` → True.

## 5. Ordenar sem `Sort`
`procedure OrdenarPesos(var APesos: array of Double);` — bubble sort, do menor para o maior.
Pergunta que pode vir depois: "qual a complexidade?" → O(n²). "E o `TList.Sort`?" → QuickSort, O(n log n) em média.

## 6. Contar entregas por UF
Dada uma `TStringList` com UFs repetidas (`SP, RJ, SP, MG, SP`), devolva o total por UF (`SP=3, RJ=1, MG=1`).
Dica: `TDictionary<string, Integer>` (unit `System.Generics.Collections`).
