defmodule HelloRunnerTest do
  @moduledoc """
  What a runner can prove without its host running or a provider key: that it
  builds the agent from what the runner API serves, with the tool bound to the
  code that lives here.
  """

  use ExUnit.Case, async: false

  # What hello_agent's runner API answers for the `hello` agent and its tool.
  @definition %{
    "agent_key" => "hello",
    "system_prompt" => "You greet people. The person is called {{name}}.",
    "model" => %{"provider" => "grok", "model" => "grok-4"},
    "tools" => ["clock"],
    "context_variables" => [%{"name" => "name", "type" => "string", "required" => true}]
  }

  @contract %{
    "name" => "clock",
    "description" => "The current time.",
    "input_schema" => %{"type" => "object", "properties" => %{}},
    "version" => 1,
    "status" => "ready",
    "side_effect_free" => true
  }

  setup do
    test = self()

    Req.Test.stub(HelloRunner.FakeHost, fn conn ->
      send(test, {:asked, conn.request_path})

      body =
        case conn.request_path do
          "/atelier/api/runner/v1/agents/hello/definition" -> %{"definition" => @definition}
          "/atelier/api/runner/v1/tools/contracts" -> %{"contracts" => [@contract]}
          _ -> %{"error" => %{"code" => "not_found"}}
        end

      conn
      |> Plug.Conn.put_resp_content_type("application/json")
      |> Plug.Conn.send_resp(if(body["error"], do: 404, else: 200), Jason.encode!(body))
    end)

    Req.Test.allow(HelloRunner.FakeHost, self(), Process.whereis(Atelier.Traces.Collector))
    Atelier.Resolver.invalidate_all()
    :ok
  end

  test "builds the agent from the host's definition, with the tool bound here" do
    assert {:ok, agent} = HelloRunner.build("Ada", "conv-1")

    assert agent.base_system_prompt =~ "is called Ada."
    assert [%LangChain.Function{name: "clock"}] = agent.tools

    assert_received {:asked, "/atelier/api/runner/v1/agents/hello/definition"}
    assert_received {:asked, "/atelier/api/runner/v1/tools/contracts"}
  end

  test "asked to stream, the agent carries the middleware that streams it" do
    assert {:ok, agent} = HelloRunner.build("Ada", "conv-2", stream: "greet-ada")

    assert Enum.any?(
             agent.middleware,
             &match?(%{module: Atelier.Runtime.Sagents.Streaming}, &1)
           )
  end

  test "the tool it binds is this project's code" do
    assert Atelier.Tools.Implementations.implementation("clock") == HelloRunner.Tools.Clock
  end

  test "no database is anywhere in what this project installs" do
    refute Code.ensure_loaded?(Ecto.Adapters.SQL)
    refute Code.ensure_loaded?(Postgrex)
    refute Code.ensure_loaded?(Atelier.Store.Ecto)
  end
end
