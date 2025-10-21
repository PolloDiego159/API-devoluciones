defmodule Tienda.Repo.Migrations.CreatePurchaseItems do
  use Ecto.Migration

  def change do
    create table(:purchase_items) do
      add :quantity, :integer
      add :unit_price, :decimal
      add :purchase_id, references(:purchases, on_delete: :nothing)
      add :product_id, references(:products, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:purchase_items, [:purchase_id])
    create index(:purchase_items, [:product_id])
  end
end
