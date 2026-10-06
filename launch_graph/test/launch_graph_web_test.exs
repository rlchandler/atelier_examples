defmodule LaunchGraphWebTest do
  @moduledoc "The builder's screens answer on this app's endpoint."

  use ExUnit.Case, async: false

  import Phoenix.ConnTest

  @endpoint LaunchGraphWeb.Endpoint

  setup do
    :ok = Ecto.Adapters.SQL.Sandbox.checkout(LaunchGraph.Repo)
    {:ok, conn: build_conn()}
  end

  test "the root points at the launch page", %{conn: conn} do
    assert redirected_to(get(conn, "/")) == "/launch"
  end

  test "the agent index lists the composition's agents", %{conn: conn} do
    html = conn |> get("/atelier") |> html_response(200)

    assert html =~ "launch:scope"
    assert html =~ "launch:review"
    assert html =~ ~s(src="/assets/js/app.js")
  end
end
