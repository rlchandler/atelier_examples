defmodule LaunchGraphWeb.LaunchLiveTest do
  @moduledoc """
  The page runs the graph to its gate, shows each node event as it lands, and
  announces once approved.
  """

  use ExUnit.Case, async: false

  import Atelier.Test
  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  @endpoint LaunchGraphWeb.Endpoint

  setup do
    :ok = Ecto.Adapters.SQL.Sandbox.checkout(LaunchGraph.Repo)
    Ecto.Adapters.SQL.Sandbox.mode(LaunchGraph.Repo, {:shared, self()})

    install_stub_runtime(
      content: fn
        %{agent_key: "launch:classify"}, _input, _opts -> "general"
        %{agent_key: "launch:review"}, _input, _opts -> "SHIP"
        %{agent_key: "launch:announce"}, _input, _opts -> "The tour is live."
        %{agent_key: key}, _input, _opts -> "answer from #{key}"
      end
    )

    {:ok, conn: build_conn()}
  end

  test "runs to the gate with its events, and announces once approved", %{conn: conn} do
    {:ok, view, html} = live(conn, "/launch")
    assert html =~ "Write the brief"

    view |> form("form", request: "an onboarding tour") |> render_submit()

    gated = render_async(view)
    assert gated =~ "Scope — completed"
    assert gated =~ "Architecture · skipped"
    assert gated =~ "answer from launch:draft"
    assert gated =~ "Approve the brief"
    refute gated =~ "The tour is live."

    view |> element("button", "Approve the brief") |> render_click()

    done = render_async(view)
    assert done =~ "The tour is live."
    assert done =~ "/atelier/traces"
  end

  test "ignores an empty request", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/launch")

    refute view |> form("form", request: " ") |> render_submit() =~ "Working"
  end
end
