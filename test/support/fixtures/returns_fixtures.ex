defmodule Tienda.ReturnsFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `Tienda.Returns` context.
  """

  @doc """
  Generate a return.
  """
  def return_fixture(attrs \\ %{}) do
    {:ok, return} =
      attrs
      |> Enum.into(%{
        quantity: 42,
        reason: "some reason",
        return_date: ~U[2025-10-03 04:38:00Z],
        status: "some status"
      })
      |> Tienda.Returns.create_return()

    return
  end
end
