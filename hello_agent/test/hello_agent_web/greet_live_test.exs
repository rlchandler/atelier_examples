defmodule HelloAgentWeb.GreetLiveTest do
  @moduledoc """
  The page runs the agent and shows what came back. The agent itself is
  swapped for a stand-in here — what is under test is the page.
  """

  use ExUnit.Case, async: false

  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  @endpoint HelloAgentWeb.Endpoint

  defmodule StubGreeter do
    # Streams the greeting a word at a time, then waits to be let go — so a
    # test can see the page mid-run.
    def greet("Ada", conversation_id) do
      send(Application.get_env(:hello_agent, :greet_test_pid), {:greeting, self()})
      Atelier.Stream.emit(conversation_id, :delta, %{"text" => "Hello "})
      Atelier.Stream.emit(conversation_id, :delta, %{"text" => "Ada"})

      receive do
        :go -> :ok
      after
        5_000 -> :ok
      end

      Atelier.Stream.done(conversation_id)
      {:ok, "Hello Ada!"}
    end

    def greet("Grace", _conversation_id), do: {:ok, "Hello Grace! It is noon."}
    def greet(_name, _conversation_id), do: {:error, :provider_down}
  end

  setup do
    :ok = Ecto.Adapters.SQL.Sandbox.checkout(HelloAgent.Repo)
    Ecto.Adapters.SQL.Sandbox.mode(HelloAgent.Repo, {:shared, self()})
    Application.put_env(:hello_agent, :greeter, StubGreeter)
    on_exit(fn -> Application.delete_env(:hello_agent, :greeter) end)
    {:ok, conn: build_conn()}
  end

  test "greets the name typed in", %{conn: conn} do
    {:ok, view, html} = live(conn, "/greet")
    assert html =~ "Greet me"

    view |> form("form", name: "Grace") |> render_submit()

    assert render_async(view) =~ "Hello Grace! It is noon."
  end

  test "shows the greeting as it is written", %{conn: conn} do
    Application.put_env(:hello_agent, :greet_test_pid, self())
    on_exit(fn -> Application.delete_env(:hello_agent, :greet_test_pid) end)

    {:ok, view, _html} = live(conn, "/greet")
    view |> form("form", name: "Ada") |> render_submit()

    assert_receive {:greeting, greeter}, 2_000
    assert render(view) =~ "Hello Ada"

    send(greeter, :go)
    assert render_async(view) =~ "Hello Ada!"
  end

  test "shows a failure rather than hiding it", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/greet")

    view |> form("form", name: "Nobody") |> render_submit()

    assert render_async(view) =~ "provider_down"
  end

  test "ignores an empty name", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/greet")

    refute view |> form("form", name: "  ") |> render_submit() =~ "Greeting…"
  end
end
