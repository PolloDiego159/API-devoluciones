defmodule TiendaWeb.Router do
  use TiendaWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {TiendaWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", TiendaWeb do
    pipe_through :browser

    get "/", PageController, :home
    live "/returns", ReturnLive.Index, :index
  end

  # Other scopes may use custom stacks.
  # scope "/api", TiendaWeb do
  #   pipe_through :api
  # end
end