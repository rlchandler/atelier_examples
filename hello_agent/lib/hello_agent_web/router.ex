defmodule HelloAgentWeb.Router do
  @moduledoc """
  The builder, mounted at `/atelier`, and the runner API at
  `/atelier/api/runner`.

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
    plug(HelloAgentWeb.Plugs.Actor)
  end

  scope "/" do
    pipe_through(:browser)

    get("/", HelloAgentWeb.HomeController, :index)

    live_session :pages, root_layout: {HelloAgentWeb.Layouts, :root} do
      live("/greet", HelloAgentWeb.GreetLive, :index)
      live("/watch/:stream", HelloAgentWeb.WatchLive, :index)
    end

    atelier("/atelier")
  end

  # The runner API, for `hello_runner` beside this app — the same agent run
  # from a process with no database. Outside the browser pipeline: a runner has
  # no session and no CSRF token, and authenticates with its own key.
  scope "/" do
    atelier_runner_api("/atelier/api/runner")
  end
end
