defmodule CreditCardLedger.Entity.UserTest do
  @moduledoc false

  use ExUnit.Case
  alias CreditCardLedger.Entity.User
  alias CreditCardLedger.Repo
  alias Ecto.Adapters.SQL

  setup do
    :ok = Sandbox.checkout(Repo)
  end

  test "save a user in the database" do
    params = %{
      fullname: "Some Body"
    }

    changeset = User.cast(params)
    Repo.insert(changeset)

    users = Repo.all(User)

    assert [%User{}] = users
  end
end
