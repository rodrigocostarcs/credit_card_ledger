defmodule CreditCardLedger.Repo.Migrations.CreateUsresTable do
  use Ecto.Migration

  def change do
    create table(:users, primary_key: false) do
      add :id, :uuid, primary_key: true
      add :fullname, :string, null: false
      add :credit_limit, :float, null: false
      add :inserted_at, :naive_datetime
    end
  end
end
