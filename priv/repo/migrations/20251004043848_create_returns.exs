defmodule Tienda.Repo.Migrations.CreateReturns do
  use Ecto.Migration

  def change do
    create table(:returns) do
      add :quantity, :integer
      add :reason, :text
      add :status, :string
      add :return_date, :utc_datetime
      add :purchase_id, references(:purchases, on_delete: :nothing)
      add :product_id, references(:products, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:returns, [:purchase_id])
    create index(:returns, [:product_id])
  end
end
