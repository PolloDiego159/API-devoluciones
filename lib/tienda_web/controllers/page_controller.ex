defmodule TiendaWeb.PageController do
  use TiendaWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
