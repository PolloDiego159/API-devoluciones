defmodule Tienda.Returns do
  import Ecto.Query, warn: false
  alias Tienda.Repo
  alias Tienda.Returns.Return

  
  def list_returns do
    Return
    |> preload([:purchase, :product])
    |> Repo.all()
  end

  def get_return!(id) do
    Return
    |> Repo.get!(id)
    |> Repo.preload([:purchase, :product])
  end

  def create_return(attrs \\ %{}) do
    %Return{}
    |> Return.changeset(attrs)
    |> Repo.insert()
  end

  def update_return(%Return{} = return, attrs) do
    return
    |> Return.changeset(attrs)
    |> Repo.update()
  end

  def delete_return(%Return{} = return) do
    Repo.delete(return)
  end

  def change_return(%Return{} = return, attrs \\ %{}) do
    Return.changeset(return, attrs)
  end

  def create_return_from_purchase_item(purchase_id, product_id, reason \\ "Devolución solicitada por cliente") do
  # Verificar si ya existe una devolución para este producto en esta compra
  existing_return = get_return_by_purchase_and_product(purchase_id, product_id)
  
  if existing_return do
    {:error, "Ya existe una devolución para este producto en esta compra"}
  else
    # Buscar el item de compra para obtener la cantidad
    purchase_item = Tienda.PurchaseItems.get_purchase_item_by_purchase_and_product(purchase_id, product_id)
    
    if purchase_item do
      # Obtener la compra para verificar la fecha
      purchase = Tienda.Purchases.get_purchase!(purchase_id)
      
      # Validar que la compra no tenga más de 5 días
      if valid_for_return?(purchase.purchase_date) do
        create_return(%{
          purchase_id: purchase_id,
          product_id: product_id,
          quantity: purchase_item.quantity,
          reason: reason,
          status: "pending"
        })
      else
        {:error, "La compra tiene más de 5 días y no puede ser devuelta"}
      end
    else
      {:error, "Item de compra no encontrado"}
    end
  end
end

  def get_return_by_purchase_and_product(purchase_id, product_id) do
    Return
    |> where(purchase_id: ^purchase_id, product_id: ^product_id)
    |> Repo.one()
  end

  def approve_return(return_id) do
    case get_return!(return_id) do
      nil -> {:error, "Return not found"}
      return -> update_return(return, %{status: "approved"})
    end
  end

  def complete_return(return_id) do
    return = get_return!(return_id)
    update_return(return, %{status: "completed", return_date: DateTime.utc_now()})
  end

  
  def valid_for_return?(purchase_date) do
    today = Date.utc_today()
    purchase_date = DateTime.to_date(purchase_date)
    days_since_purchase = Date.diff(today, purchase_date)
    days_since_purchase <= 5
  end
  
  def days_since_purchase(purchase_date) do
    today = Date.utc_today()
    purchase_date = DateTime.to_date(purchase_date)
    Date.diff(today, purchase_date)
  end

  
  def list_returns_for_purchase(purchase_id) do
    Return
    |> where(purchase_id: ^purchase_id)
    |> Repo.all()
  end
  
end