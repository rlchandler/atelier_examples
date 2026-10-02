defmodule StoryDriverWebTest do
  @moduledoc "The builder's screens answer on this app's endpoint."

  use ExUnit.Case, async: false

  import Phoenix.ConnTest

  @endpoint StoryDriverWeb.Endpoint

  setup do
    :ok = Ecto.Adapters.SQL.Sandbox.checkout(StoryDriver.Repo)
    {:ok, conn: build_conn()}
  end

  test "the root points at the story page", %{conn: conn} do
    assert redirected_to(get(conn, "/")) == "/story"
  end

  test "the agent index lists the composition's agents", %{conn: conn} do
    html = conn |> get("/atelier") |> html_response(200)

    assert html =~ "story:outline"
    assert html =~ "story:draft"
    assert html =~ ~s(src="/assets/js/app.js")
  end
end
