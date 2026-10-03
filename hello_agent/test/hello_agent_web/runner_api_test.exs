defmodule HelloAgentWeb.RunnerAPITest do
  @moduledoc """
  The runner API this app serves to `hello_runner`: reachable without a browser
  session, and closed to anybody without a key.
  """

  use ExUnit.Case, async: false

  import Plug.Conn
  import Phoenix.ConnTest

  @endpoint HelloAgentWeb.Endpoint
  @key "hello-runner-dev-key-0123456789"

  setup do
    :ok = Ecto.Adapters.SQL.Sandbox.checkout(HelloAgent.Repo)
    :ok
  end

  test "serves the hello agent's live definition to a runner with the key" do
    conn =
      build_conn()
      |> put_req_header("authorization", "Bearer " <> @key)
      |> get("/atelier/api/runner/v1/agents/hello/definition")

    assert %{"definition" => %{"agent_key" => "hello", "tools" => ["clock"]}} =
             json_response(conn, 200)
  end

  test "refuses one without" do
    conn = get(build_conn(), "/atelier/api/runner/v1/agents/hello/definition")
    assert json_response(conn, 401)
  end
end
