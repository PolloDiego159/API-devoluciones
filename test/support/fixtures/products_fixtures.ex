defmodule Tienda.ProductsFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `Tienda.Products` context.
  """

  @doc """
  Generate a product.
  """
  def product_fixture(attrs \\ %{}) do
    {:ok, product} =
      attrs
      |> Enum.into(%{
        category: "some category",
        description: "some description",
        name: "some name",
        price: "120.5",
        sku: "some sku"
      })
      |> Tienda.Products.create_product()

    product
  end
end
