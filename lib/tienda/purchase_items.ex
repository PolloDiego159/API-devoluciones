defmodule Tienda.PurchaseItems do
  import Ecto.Query, warn: false
  alias Tienda.Repo
  alias Tienda.PurchaseItems.PurchaseItem

  # Funciones generadas por el mix phx.gen.context
  def list_purchase_items do
    Repo.all(PurchaseItem)
  end

  def get_purchase_item!(id), do: Repo.get!(PurchaseItem, id)

  def create_purchase_item(attrs \\ %{}) do
    %PurchaseItem{}
    |> PurchaseItem.changeset(attrs)
    |> Repo.insert()
  end

  def update_purchase_item(%PurchaseItem{} = purchase_item, attrs) do
    purchase_item
    |> PurchaseItem.changeset(attrs)
    |> Repo.update()
  end

  def delete_purchase_item(%PurchaseItem{} = purchase_item) do
    Repo.delete(purchase_item)
  end

  def change_purchase_item(%PurchaseItem{} = purchase_item, attrs \\ %{}) do
    PurchaseItem.changeset(purchase_item, attrs)
  end

  # Métodos específicos
  def get_purchase_item_by_purchase_and_product(purchase_id, product_id) do
    PurchaseItem
    |> where(purchase_id: ^purchase_id, product_id: ^product_id)
    |> Repo.one()
  end

  def get_purchase_items_by_purchase(purchase_id) do
    PurchaseItem
    |> where(purchase_id: ^purchase_id)
    |> preload(:product)
    |> Repo.all()
  end
end