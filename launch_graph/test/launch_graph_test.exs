defmodule LaunchGraphTest do
  @moduledoc """
  What a host can prove about a graph composition without paying a provider.

  Every agent is answered by the stub runtime, which sees what each node was
  handed — so a test can steer the classifier, make a draft too long, or have
  the reviewer refuse, and watch the engine take the road the graph says.
  """

  use ExUnit.Case, async: false

  import Atelier.Test

  alias LaunchGraph.{Host, Launch}

  @long_draft String.duplicate("word ", 300)

  setup do
    :ok = Ecto.Adapters.SQL.Sandbox.checkout(LaunchGraph.Repo)
    Atelier.invalidate_all()
    on_exit(&Atelier.invalidate_all/0)
    :ok
  end

  # Each agent's canned answer, overridable per test. A function answer is
  # handed the node's input, rendered, so it can react to what it was given.
  defp stub(overrides \\ %{}) do
    answers =
      Map.merge(
        %{
          "launch:scope" => "Webhooks for the billing API, for integrators.",
          "launch:audience" => "Integrators; support.",
          "launch:risks" => "1. Retries flood endpoints.",
          "launch:classify" => fn input ->
            if input =~ "API", do: "technical", else: "general"
          end,
          "launch:architecture" => "New endpoint: POST /webhooks.",
          "launch:draft" => "A short brief.",
          "launch:review" => "SHIP",
          "launch:announce" => "Webhooks are here."
        },
        overrides
      )

    install_stub_runtime(
      content: fn %{agent_key: key}, input, _opts ->
        case Map.fetch!(answers, key) do
          fun when is_function(fun, 1) -> fun.(inspect(input))
          text -> text
        end
      end
    )
  end

  defp run_to_gate(request) do
    {:ok, run} = Launch.start(request, author())
    Launch.advance(run)
  end

  defp node(run, name), do: Enum.find(Launch.nodes(run), &(&1.name == name))

  defp handed(run, label) do
    run
    |> Atelier.node_runs()
    |> Enum.filter(&(&1.label =~ label))
    |> List.last()
    |> Map.fetch!(:request)
    |> inspect()
  end

  test "the migration imported an eight-node graph, every node pinned" do
    version = Atelier.composition_version(Launch.composition_key())
    nodes = version.topology["nodes"]

    assert version.pattern == "graph"
    assert length(nodes) == 8
    assert Enum.all?(nodes, &(&1["agent_version"] == 1))
    assert length(version.topology["edges"]) == 9
  end

  test "every check the graph names is one the host offers" do
    offered = MapSet.new(Host.verifications(), & &1.name)
    version = Atelier.composition_version(Launch.composition_key())

    for %{"verify" => name} <- version.topology["nodes"] do
      assert name in offered
    end
  end

  test "a general launch skips Architecture, joins anyway, and parks at the gate" do
    stub(%{"launch:scope" => "A new onboarding tour for first-time users."})

    assert {:gated, run, %{"label" => "Announce"} = gate} = run_to_gate("an onboarding tour")

    assert node(run, "Classify").output == "general"
    assert %{status: :skipped, output: "no branch into it was taken"} = node(run, "Architecture")
    assert node(run, "Draft").status == :completed
    assert node(run, "Announce").status == :pending

    {:ok, run} = Launch.approve(run, gate, author())
    assert {:done, run} = Launch.advance(run)
    assert node(run, "Announce").output == "Webhooks are here."
  end

  test "a technical launch takes the conditional edge, and Draft is handed its notes" do
    stub()

    assert {:gated, run, _gate} = run_to_gate("billing webhooks")

    assert node(run, "Classify").output == "technical"
    assert node(run, "Architecture").status == :completed
    assert handed(run, "Draft") =~ "POST /webhooks"
  end

  test "an over-long draft is repaired in place, told why" do
    stub(%{
      "launch:draft" => fn input ->
        if input =~ "Cut it to at most 200", do: "A short brief.", else: @long_draft
      end
    })

    {:ok, run} = Launch.start("billing webhooks", author())
    Phoenix.PubSub.subscribe(LaunchGraph.PubSub, Host.topic(run.id))

    assert {:gated, run, _gate} = Launch.advance(run)
    assert node(run, "Draft").output == "A short brief."
    assert_received {:node, :repairing, "Draft", %{attempt: 1}}
    assert Launch.rewinds(run) == 0
  end

  test "a reviewer who asks for changes sends the run back to Draft" do
    stub(%{
      "launch:draft" => fn input ->
        if input =~ "reviewer asked for changes",
          do: "Brief v2, naming the retry risk.",
          else: "Brief v1."
      end,
      "launch:review" => fn input ->
        if input =~ "v2", do: "SHIP", else: "REVISE\nSay how retries are limited."
      end
    })

    assert {:gated, run, _gate} = run_to_gate("billing webhooks")

    assert Launch.rewinds(run) == 1
    assert node(run, "Draft").output == "Brief v2, naming the retry risk."
    assert handed(run, "Draft") =~ "Say how retries are limited."
  end

  test "a reviewer who is never satisfied fails the run at Review" do
    stub(%{"launch:review" => "REVISE\nStill not right."})

    assert {:failed, _run, %{"label" => "Review"}, reason} = run_to_gate("billing webhooks")
    assert reason =~ "Still not right."
  end
end
