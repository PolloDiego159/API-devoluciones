defmodule Tienda.Products.Product do
  use Ecto.Schema
  import Ecto.Changeset

  schema "products" do
    field :name, :string
    field :price, :decimal
    field :description, :string
    field :category, :string
    field :sku, :string

    has_many :purchase_items, Tienda.PurchaseItems.PurchaseItem
    has_many :returns, Tienda.Returns.Return

    timestamps()
  end

  @doc false
  def changeset(product, attrs) do
    product
    |> cast(attrs, [:name, :price, :description, :category, :sku])
    |> validate_required([:name, :price, :sku])
    |> unique_constraint(:sku)
  end
end