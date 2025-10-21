defmodule Tienda.Purchases.Purchase do
  use Ecto.Schema
  import Ecto.Changeset

  schema "purchases" do
    field :customer_id, :integer
    field :customer_name, :string
    field :total, :decimal
    field :purchase_date, :utc_datetime

    has_many :purchase_items, Tienda.PurchaseItems.PurchaseItem
    has_many :returns, Tienda.Returns.Return
    # has_many :products, through: [:purchase_items, :product] # Comentar esta línea por ahora

    timestamps()
  end

  @doc false
  def changeset(purchase, attrs) do
    purchase
    |> cast(attrs, [:customer_id, :customer_name, :total, :purchase_date])
    |> validate_required([:customer_id, :customer_name, :total, :purchase_date])
  end
end