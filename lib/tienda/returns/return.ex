defmodule Tienda.Returns.Return do
  use Ecto.Schema
  import Ecto.Changeset

  @statuses ["pending", "approved", "rejected", "completed"]

  schema "returns" do
    field :quantity, :integer
    field :reason, :string
    field :status, :string, default: "pending"
    field :return_date, :utc_datetime

    belongs_to :purchase, Tienda.Purchases.Purchase
    belongs_to :product, Tienda.Products.Product

    timestamps()
  end

  @doc false
  def changeset(return, attrs) do
    return
    |> cast(attrs, [:purchase_id, :product_id, :quantity, :reason, :status, :return_date])
    |> validate_required([:purchase_id, :product_id, :quantity, :reason, :status])
    |> validate_inclusion(:status, @statuses)
    |> validate_number(:quantity, greater_than: 0)
    |> assoc_constraint(:purchase)
    |> assoc_constraint(:product)
  end

  def statuses, do: @statuses
end