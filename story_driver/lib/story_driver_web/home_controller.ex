defmodule StoryDriverWeb.HomeController do
  @moduledoc "The root: straight to the story page."

  use Phoenix.Controller, formats: [:html]

  def index(conn, _params), do: redirect(conn, to: "/story")
end
