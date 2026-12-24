defmodule CreditCardLedger.Entity.User do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}

  schema "users" do
    field(:fullname, :string)
    field(:inserted_at, :naive_datetime)
  end

  def cast(params) do
  end
end
