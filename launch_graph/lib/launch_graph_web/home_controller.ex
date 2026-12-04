defmodule LaunchGraphWeb.HomeController do
  @moduledoc "The root: straight to the launch page."

  use Phoenix.Controller, formats: [:html]

  def index(conn, _params), do: redirect(conn, to: "/launch")
end
