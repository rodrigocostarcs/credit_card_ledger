# Credit Card Ledger

Aplicação em Elixir para registrar transações e controlar o limite de crédito de cada usuário. Os dados ficam no MySQL e as operações de crédito são chamadas pelo IEx. Por enquanto, a única rota HTTP disponível é `GET /`.

## Preparar o ambiente

Você precisa de Elixir compatível com `~> 1.17`, Erlang/OTP e MySQL em execução. Confira as credenciais em [config/config.exs](config/config.exs). Por padrão, o Ecto usa o usuário `root` em `localhost:3306`.

Na raiz do projeto, instale as dependências, crie o banco `credit_card_ledger_dev` e aplique as migrations.

```bash
mix deps.get
mix ecto.create
mix ecto.migrate
iex -S mix
```

O último comando abre o console e inicia o servidor HTTP na porta `4001`.

## Registrar uma transação no IEx

Crie um usuário com limite de 2.000 e salve-o para obter o UUID gerado pelo Ecto.

```elixir
alias CreditCardLedger.{Repo, SafeTransaction}
alias CreditCardLedger.Entity.{User, Transaction}

user = User.cast(%{fullname: "Ana Costa", credit_limit: 2000})
{:ok, user} = Repo.insert(user)
user.id
```

Com esse usuário recém-criado, registre uma compra de 123 e tente outra de 1.878.

```elixir
{:ok, compra} = SafeTransaction.add_transaction(user.id, 123)
compra.amount
# 123.0

SafeTransaction.add_transaction(user.id, 1878)
# :error
```

A primeira compra deixa 1.877 disponíveis. A segunda ultrapassaria o limite em 1 e é recusada. Uma compra de exatamente 1.877 ainda caberia no limite.

Para conferir os lançamentos gravados, consulte o usuário pelo UUID.

```elixir
Repo.all_by(Transaction, user_id: user.id)
```

Os dados permanecem no banco depois que você fecha o IEx. Para reutilizar o usuário em outra sessão, defina os aliases novamente e substitua o texto abaixo pelo UUID obtido em `user.id`.

```elixir
user = Repo.get!(User, "UUID_DO_USUARIO")
```

## Como o limite é verificado

1. `SafeTransaction` usa um `DynamicSupervisor` para iniciar ou localizar um `AccountWorker` por usuário.
2. O worker é um `GenServer` que processa uma chamada por vez para aquele usuário na mesma instância da aplicação.
3. `CreditCardLedger.Transaction` soma os lançamentos do usuário no MySQL. Se não houver lançamentos, `COALESCE` retorna zero.
4. Se a soma mais o novo valor for menor ou igual ao limite, o Ecto grava a transação.

Para inspecionar o worker no IEx, obtenha o PID e confira se o processo está ativo.

```elixir
{:ok, pid} = SafeTransaction.get_or_create_worker(user.id)
Process.alive?(pid)
```

> Cada chamada aprovada grava uma nova transação. Se uma chamada falhar após o banco confirmar a gravação, confira os lançamentos antes de tentar novamente.

## Verificar o servidor HTTP

Com o IEx aberto, execute em outro terminal o comando abaixo. A resposta esperada é `200 OK` com o texto `ola`.

```bash
curl -i http://localhost:4001/
```

Para executar somente a aplicação, sem o console interativo, use `mix run --no-halt`. Escolha uma forma de inicialização por vez, pois ambas usam a porta `4001`. O erro `:eaddrinuse` indica que a porta já está ocupada.

## Testes e análise estática

```bash
mix test
mix lint
```

O alias `mix test` cria o banco `credit_card_ledger_test` se necessário e aplica as migrations pendentes antes de executar o ExUnit. Como a aplicação também inicia o servidor durante os testes, deixe a porta `4001` livre.

O comando `mix lint` executa o Credo em modo estrito.
