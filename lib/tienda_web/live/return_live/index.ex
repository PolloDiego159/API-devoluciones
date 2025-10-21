defmodule TiendaWeb.ReturnLive.Index do
  use TiendaWeb, :live_view

  alias Tienda.Purchases
  alias Tienda.Returns

  @impl true
  def mount(_params, _session, socket) do
    customer_id = 1
    
    purchases = Purchases.get_customer_purchases(customer_id)
    
    {:ok, 
     socket
     |> assign(:customer_id, customer_id)
     |> assign(:purchases, purchases)
     |> assign(:returns, Returns.list_returns())
     |> assign(:show_confirm_modal, false)
     |> assign(:pending_return_purchase, nil)
     |> assign(:pending_return_product, nil)}
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, "Mis Compras y Devoluciones")
  end

  @impl true
  def handle_event("confirm_return", %{"purchase_id" => purchase_id, "product_id" => product_id}, socket) do
    # Este evento solo abre el modal de confirmación
    purchase = Purchases.get_purchase!(String.to_integer(purchase_id))
    product = Tienda.Products.get_product!(String.to_integer(product_id))
    
    {:noreply,
     socket
     |> assign(:show_confirm_modal, true)
     |> assign(:pending_return_purchase, purchase)
     |> assign(:pending_return_product, product)}
  end

  # SOLUCIÓN: Solo una cláusula para "create_return"
  def handle_event("create_return", _params, socket) do
    purchase = socket.assigns.pending_return_purchase
    product = socket.assigns.pending_return_product
    
    if purchase && product do
      case Returns.create_return_from_purchase_item(purchase.id, product.id) do
        {:ok, _return} ->
          # Actualizar la lista de compras (sin el producto devuelto)
          purchases = Purchases.get_customer_purchases(socket.assigns.customer_id)
          {:noreply,
           socket
           |> put_flash(:info, "Devolución creada exitosamente")
           |> assign(:returns, Returns.list_returns())
           |> assign(:purchases, purchases)
           |> assign(:show_confirm_modal, false)
           |> assign(:pending_return_purchase, nil)
           |> assign(:pending_return_product, nil)}

        {:error, error_message} ->
          {:noreply,
           socket
           |> put_flash(:error, error_message)
           |> assign(:show_confirm_modal, false)
           |> assign(:pending_return_purchase, nil)
           |> assign(:pending_return_product, nil)}
      end
    else
      {:noreply,
       socket
       |> put_flash(:error, "Error: Datos de devolución no disponibles")
       |> assign(:show_confirm_modal, false)}
    end
  end

  def handle_event("cancel_return", _params, socket) do
    {:noreply,
     socket
     |> assign(:show_confirm_modal, false)
     |> assign(:pending_return_purchase, nil)
     |> assign(:pending_return_product, nil)}
  end

  def handle_event("approve_return", %{"id" => id}, socket) do
    case Returns.approve_return(String.to_integer(id)) do
      {:ok, _return} ->
        {:noreply,
         socket
         |> put_flash(:info, "Devolución aprobada")
         |> assign(:returns, Returns.list_returns())}

      {:error, _} ->
        {:noreply,
         socket
         |> put_flash(:error, "Error al aprobar la devolución")}
    end
  end
end