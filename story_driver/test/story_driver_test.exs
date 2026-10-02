defmodule StoryDriverTest do
  @moduledoc """
  What a host can prove about its composition without paying a provider.
  """

  use ExUnit.Case, async: false

  import Atelier.Test

  setup do
    :ok = Ecto.Adapters.SQL.Sandbox.checkout(StoryDriver.Repo)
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
      version = Atelier.composition_version(StoryDriver.Story.composition_key())
      nodes = version.topology["nodes"]

      assert Enum.map(nodes, & &1["label"]) == ["Outline", "Write"]
      assert Enum.map(nodes, & &1["agent_version"]) == [1, 1]
      assert Enum.map(nodes, & &1["gate"]) == [nil, "approval"]
    end

    test "one drive reaches the gate; the next, after approval, reaches the end" do
      request = StoryDriver.Stories.create("a topic")

      assert {:ok, :gated} = drive(request)

      request = StoryDriver.Stories.get(request.id)
      assert request.status == :awaiting_approval
      assert is_binary(request.run_id)
      assert StoryDriver.Story.nodes(Atelier.run(request.run_id)) |> length() == 1

      StoryDriver.Stories.approve(request.id, author())
      assert {:ok, :done} = drive(StoryDriver.Stories.get(request.id))

      request = StoryDriver.Stories.get(request.id)
      assert request.status == :done

      assert Enum.map(StoryDriver.Story.nodes(Atelier.run(request.run_id)), & &1.output) ==
               ["1. A\n2. B\n3. C", "A, then B, then C."]

      # Approving was recorded against the node that was gated, by the driver,
      # from the request — an approval belongs to a node, not to the run.
      approved_by = Atelier.run(request.run_id).execution["approved_by"]
      assert [{_node_id, id}] = Map.to_list(approved_by)
      assert id == author().id
    end

    test "driving again without an approval parks it again, and starts nothing new" do
      request = StoryDriver.Stories.create("a topic")
      {:ok, :gated} = drive(request)
      run_id = StoryDriver.Stories.get(request.id).run_id

      assert {:ok, :gated} = drive(StoryDriver.Stories.get(request.id))
      assert StoryDriver.Stories.get(request.id).run_id == run_id
    end

    defp drive(request), do: Atelier.Engine.Driver.drive(StoryDriver.Story, request)
  end
end
