alias CreditCardLedger.Repo
alias CreditCardLedger.Entity.{User, Transaction}
alias CreditCardLedger.SafeTransaction

 user = User.cast(%{fullname: "karol costa", credit_limit: 2000})

 "b9b8d218-0443-4c26-af48-f21b7970e76d"

  user = Repo.get_by!(User, id:  "b9b8d218-0443-4c26-af48-f21b7970e76d")

{:ok, pid} = SafeTransaction.get_or_create_worker(user.id)
  GenServer.call(pid, {:add_transaction, %{user_id: user.id, amount: 123}})



  CreditCardLedger.SafeTransaction.add_transaction(user.id, 3333333)