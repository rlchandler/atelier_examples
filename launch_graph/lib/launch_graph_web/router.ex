defmodule LaunchGraphWeb.Router do
  @moduledoc """
  The builder, mounted at `/atelier`.

  `atelier/2` expands inside this router rather than behind a `forward`, so
  the `:browser` pipeline applies and the LiveView socket connects the way it
  does for any other page. The only thing the library needs from the pipeline
  is an `Atelier.Actor` in `conn.assigns.atelier_actor`, which is what the
  plug below puts there.
  """

  use Phoenix.Router, helpers: false
  use Atelier.Router

  import Plug.Conn
  import Phoenix.Controller
  import Phoenix.LiveView.Router

  pipeline :browser do
    plug(:accepts, ["html"])
    plug(:fetch_session)
    plug(:fetch_flash)
    plug(:protect_from_forgery)
    plug(:put_secure_browser_headers)
    plug(LaunchGraphWeb.Plugs.Actor)
  end

  scope "/" do
    pipe_through(:browser)

    get("/", LaunchGraphWeb.HomeController, :index)

    live_session :pages, root_layout: {LaunchGraphWeb.Layouts, :root} do
      live("/launch", LaunchGraphWeb.LaunchLive, :index)
    end

    atelier("/atelier")
  end
end
