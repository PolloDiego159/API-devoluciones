defmodule Tienda.PurchaseItems.PurchaseItem do
  use Ecto.Schema
  import Ecto.Changeset

  schema "purchase_items" do
    field :quantity, :integer
    field :unit_price, :decimal

    belongs_to :purchase, Tienda.Purchases.Purchase
    belongs_to :product, Tienda.Products.Product

    timestamps()
  end

  @doc false
  def changeset(purchase_item, attrs) do
    purchase_item
    |> cast(attrs, [:purchase_id, :product_id, :quantity, :unit_price])
    |> validate_required([:purchase_id, :product_id, :quantity, :unit_price])
    |> assoc_constraint(:purchase)
    |> assoc_constraint(:product)
  end
end