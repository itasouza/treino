# TreinoPGLPadrao

Mesmo treino da pasta `delphi-vcl`, reescrito no padrão do ProjetoSistemaCilindros: um DataModule único (`dtmTreino`) com FDQuery, DataSetProvider e ClientDataSet montados no designer, campos persistentes e lookup no designer. Não usa DAO, interface, herança de forms nem componentes de terceiros.

| Arquivo | O que é |
|---|---|
| `untDataModuloTreino` | Conexão (lê o `config.ini`), datasets e as funções de banco: gravar, excluir, avançar status e importar CSV. |
| `untEntregaListagem` | Tela principal com os filtros, a grade e os botões. |
| `untEntregaCadastro` | Cadastro aberto em Novo, Modificar (só o peso) ou Apagar. Busca o CEP com os componentes REST do form. |
| `untFuncoes` | Cálculo do frete e regra de próxima situação. |
| `untEnum` | `TEstadoDoCadastro`. |

Copie o `config.ini` para a pasta do executável (`Win32\Debug`).

Se abrir a tela e der "Type mismatch" ou "Size mismatch" em algum campo, apague os campos daquele ClientDataSet no Fields Editor e use "Add all fields".
