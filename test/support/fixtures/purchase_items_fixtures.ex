defmodule Tienda.PurchaseItemsFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `Tienda.PurchaseItems` context.
  """

  @doc """
  Generate a purchase_item.
  """
  def purchase_item_fixture(attrs \\ %{}) do
    {:ok, purchase_item} =
      attrs
      |> Enum.into(%{
        quantity: 42,
        unit_price: "120.5"
      })
      |> Tienda.PurchaseItems.create_purchase_item()

    purchase_item
  end
end
