defmodule StoryByHandTest do
  @moduledoc """
  What a host can prove about its composition without paying a provider.
  """

  use ExUnit.Case, async: false

  import Atelier.Test

  setup do
    :ok = Ecto.Adapters.SQL.Sandbox.checkout(StoryByHand.Repo)
    Atelier.invalidate_all()
    on_exit(&Atelier.invalidate_all/0)
    :ok
  end

  describe "the story composition" do
    setup do
      install_stub_runtime(
        content: fn
          %{agent_key: "story:outline"}, _input, _opts -> "1. A\n2. B\n3. C"
          %{agent_key: "story:draft"}, _input, _opts -> "A, then B, then C."
        end
      )

      :ok
    end

    test "the migration imported it with its two nodes, both pinned" do
      version = Atelier.composition_version(StoryByHand.Story.composition_key())
      nodes = version.topology["nodes"]

      assert Enum.map(nodes, & &1["label"]) == ["Outline", "Write"]
      assert Enum.map(nodes, & &1["agent_version"]) == [1, 1]
      assert Enum.map(nodes, & &1["gate"]) == [nil, "approval"]
    end

    test "runs to the gate, then to the end once approved" do
      actor = author()

      {:ok, run} = StoryByHand.Story.start("a topic", actor)
      {:gated, run, %{"label" => "Write"} = node} = StoryByHand.Story.advance(run)
      assert StoryByHand.Story.nodes(run) == [%{name: "Outline", output: "1. A\n2. B\n3. C"}]

      {:ok, run} = StoryByHand.Story.approve(run, node, actor)
      {:done, run} = StoryByHand.Story.advance(run)

      assert Enum.map(StoryByHand.Story.nodes(run), & &1.output) ==
               ["1. A\n2. B\n3. C", "A, then B, then C."]

      # The second node was handed what the first wrote.
      [_outline, write] = Atelier.node_runs(run)
      assert write.request["messages"] |> List.last() |> Map.get("content") =~ "1. A"
    end
  end
end
