defmodule Tienda.Purchases do
  import Ecto.Query, warn: false
  alias Tienda.Repo
  alias Tienda.Purchases.Purchase


  def list_purchases do
    Repo.all(Purchase)
  end

  def get_purchase!(id), do: Repo.get!(Purchase, id)

  def create_purchase(attrs \\ %{}) do
    %Purchase{}
    |> Purchase.changeset(attrs)
    |> Repo.insert()
  end

  def update_purchase(%Purchase{} = purchase, attrs) do
    purchase
    |> Purchase.changeset(attrs)
    |> Repo.update()
  end

  def delete_purchase(%Purchase{} = purchase) do
    Repo.delete(purchase)
  end

  def change_purchase(%Purchase{} = purchase, attrs \\ %{}) do
    Purchase.changeset(purchase, attrs)
  end

  
  def get_customer_purchases(_customer_id) do
    
    purchases = 
      Purchase
      |> preload([purchase_items: :product])
      |> Repo.all()

    
    purchases
    |> Enum.map(fn purchase ->
      
      returns = Tienda.Returns.list_returns_for_purchase(purchase.id)
      
      
      filtered_items = 
        purchase.purchase_items
        |> Enum.reject(fn item ->
          returns
          |> Enum.any?(fn return -> return.product_id == item.product_id end)
        end)
      
      %{purchase | purchase_items: filtered_items}
    end)
    
    |> Enum.filter(fn purchase -> length(purchase.purchase_items) > 0 end)
  end
end