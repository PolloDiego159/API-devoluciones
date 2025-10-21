defmodule Tienda.Repo.Migrations.CreatePurchases do
  use Ecto.Migration

  def change do
    create table(:purchases) do
      add :customer_id, :integer
      add :customer_name, :string
      add :total, :decimal
      add :purchase_date, :utc_datetime

      timestamps(type: :utc_datetime)
    end
  end
end
