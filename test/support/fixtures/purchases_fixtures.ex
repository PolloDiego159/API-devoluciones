defmodule Tienda.PurchasesFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `Tienda.Purchases` context.
  """

  @doc """
  Generate a purchase.
  """
  def purchase_fixture(attrs \\ %{}) do
    {:ok, purchase} =
      attrs
      |> Enum.into(%{
        customer_id: 42,
        customer_name: "some customer_name",
        purchase_date: ~U[2025-10-03 04:38:00Z],
        total: "120.5"
      })
      |> Tienda.Purchases.create_purchase()

    purchase
  end
end
