defmodule Tienda.ReturnsTest do
  use Tienda.DataCase, async: true

  alias Tienda.Returns
  alias Tienda.Returns.Return

  describe "validaciones de devoluciones" do
    setup do
      
      {:ok, product} = 
        Tienda.Products.create_product(%{
          name: "Producto Test",
          price: 100.0,
          description: "Producto para pruebas",
          category: "Test",
          sku: "TEST-001"
        })

      # Crear una compra reciente (dentro de los 5 días)
      recent_purchase_date = DateTime.utc_now() |> DateTime.add(-2, :day)
      
      {:ok, purchase_recent} = 
        Tienda.Purchases.create_purchase(%{
          customer_id: 1,
          customer_name: "Cliente Test",
          total: 100.0,
          purchase_date: recent_purchase_date
        })

      # Crear una compra antigua (fuera de los 5 días)
      old_purchase_date = DateTime.utc_now() |> DateTime.add(-10, :day)
      
      {:ok, purchase_old} = 
        Tienda.Purchases.create_purchase(%{
          customer_id: 1,
          customer_name: "Cliente Test",
          total: 100.0,
          purchase_date: old_purchase_date
        })

      
      {:ok, _purchase_item_recent} = 
        Tienda.PurchaseItems.create_purchase_item(%{
          purchase_id: purchase_recent.id,
          product_id: product.id,
          quantity: 2,
          unit_price: 100.0
        })

      {:ok, _purchase_item_old} = 
        Tienda.PurchaseItems.create_purchase_item(%{
          purchase_id: purchase_old.id,
          product_id: product.id,
          quantity: 1,
          unit_price: 100.0
        })

      %{
        product: product,
        purchase_recent: purchase_recent,
        purchase_old: purchase_old
      }
    end

    test "valid_for_return?/1 retorna true para compras recientes", %{purchase_recent: purchase} do
      assert Returns.valid_for_return?(purchase.purchase_date) == true
    end

    test "valid_for_return?/1 retorna false para compras antiguas", %{purchase_old: purchase} do
      assert Returns.valid_for_return?(purchase.purchase_date) == false
    end

    test "days_since_purchase/1 calcula correctamente los días", %{purchase_old: purchase} do
      days = Returns.days_since_purchase(purchase.purchase_date)
      assert days >= 9
    end

    test "create_return_from_purchase_item/2 crea una devolución exitosamente", %{
      product: product,
      purchase_recent: purchase
    } do
      result = Returns.create_return_from_purchase_item(purchase.id, product.id)
      
      assert {:ok, %Return{}} = result
      
      {:ok, return} = result
      assert return.purchase_id == purchase.id
      assert return.product_id == product.id
      assert return.status == "pending"
    end

    test "create_return_from_purchase_item/2 falla para compras antiguas", %{
      product: product,
      purchase_old: purchase
    } do
      result = Returns.create_return_from_purchase_item(purchase.id, product.id)
      assert {:error, "La compra tiene más de 5 días y no puede ser devuelta"} = result
    end

    test "create_return_from_purchase_item/2 falla para producto inexistente", %{
      purchase_recent: purchase
    } do
      result = Returns.create_return_from_purchase_item(purchase.id, 99999)
      assert {:error, "Item de compra no encontrado"} = result
    end

    test "create_return/1 con parámetros válidos crea una devolución", %{
      purchase_recent: purchase,
      product: product
    } do
      valid_attrs = %{
        purchase_id: purchase.id,
        product_id: product.id,
        quantity: 1,
        reason: "Producto defectuoso",
        status: "pending"
      }

      assert {:ok, %Return{}} = Returns.create_return(valid_attrs)
    end

    test "create_return/1 falla con parámetros inválidos" do
      invalid_attrs = %{
        purchase_id: nil,
        product_id: nil,
        quantity: 0,
        reason: "",
        status: "invalid"
      }

      assert {:error, %Ecto.Changeset{}} = Returns.create_return(invalid_attrs)
    end

    test "approve_return/1 cambia el estado a approved", %{
      purchase_recent: purchase,
      product: product
    } do
      {:ok, return} = 
        Returns.create_return(%{
          purchase_id: purchase.id,
          product_id: product.id,
          quantity: 1,
          reason: "Test",
          status: "pending"
        })

      assert {:ok, approved_return} = Returns.approve_return(return.id)
      assert approved_return.status == "approved"
    end

    test "list_returns/0 retorna todas las devoluciones", %{
      purchase_recent: purchase,
      product: product
    } do
      {:ok, _return} = 
        Returns.create_return(%{
          purchase_id: purchase.id,
          product_id: product.id,
          quantity: 1,
          reason: "Test",
          status: "pending"
        })

      returns = Returns.list_returns()
      assert is_list(returns)
    end
  end

  describe "validaciones de cambioset" do
    test "changeset válido con atributos correctos" do
      {:ok, purchase} = Tienda.Purchases.create_purchase(%{
        customer_id: 1,
        customer_name: "Test",
        total: 100.0,
        purchase_date: DateTime.utc_now()
      })

      {:ok, product} = Tienda.Products.create_product(%{
        name: "Test Product",
        price: 50.0,
        description: "Test",
        category: "Test",
        sku: "TEST-001"
      })

      valid_attrs = %{
        purchase_id: purchase.id,
        product_id: product.id, 
        quantity: 2,
        reason: "Producto dañado",
        status: "pending"
      }

      changeset = Return.changeset(%Return{}, valid_attrs)
      assert changeset.valid?
    end

    test "changeset inválido con cantidad cero" do
      {:ok, purchase} = Tienda.Purchases.create_purchase(%{
        customer_id: 1,
        customer_name: "Test",
        total: 100.0,
        purchase_date: DateTime.utc_now()
      })

      {:ok, product} = Tienda.Products.create_product(%{
        name: "Test Product",
        price: 50.0,
        description: "Test",
        category: "Test",
        sku: "TEST-001"
      })

      invalid_attrs = %{
        purchase_id: purchase.id,
        product_id: product.id,
        quantity: 0,
        reason: "Test",
        status: "pending"
      }

      changeset = Return.changeset(%Return{}, invalid_attrs)
      refute changeset.valid?
    end

    test "changeset inválido con estado incorrecto" do
      {:ok, purchase} = Tienda.Purchases.create_purchase(%{
        customer_id: 1,
        customer_name: "Test",
        total: 100.0,
        purchase_date: DateTime.utc_now()
      })

      {:ok, product} = Tienda.Products.create_product(%{
        name: "Test Product",
        price: 50.0,
        description: "Test",
        category: "Test",
        sku: "TEST-001"
      })

      invalid_attrs = %{
        purchase_id: purchase.id,
        product_id: product.id,
        quantity: 1,
        reason: "Test", 
        status: "invalid_status"
      }

      changeset = Return.changeset(%Return{}, invalid_attrs)
      refute changeset.valid?
    end

    test "changeset inválido con campos requeridos faltantes" do
      invalid_attrs = %{}
      changeset = Return.changeset(%Return{}, invalid_attrs)
      refute changeset.valid?
    end
  end
end