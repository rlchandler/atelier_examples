defmodule LaunchGraph.Launch do
  @moduledoc """
  Drives the `launch` composition: open a run, advance it until it parks at
  the Announce gate or finishes, record the approval, and carry on.

  The loop is the same few lines `story_by_hand` writes for a chain, because
  the engine does not know which pattern it is running. What is different is
  what one `advance/1` can do here: run three nodes at once, skip one whose
  edge was not taken, or rewind to Draft when Review sends it back. None of
  that is this module's — it reads where the run got to afterwards.
  """

  alias Atelier.Actor

  @composition_key "launch"

  @doc "The key the composition is adopted under."
  def composition_key, do: @composition_key

  @doc """
  Open a run for `request`, without running anything yet.

  `:integration` so each node's agent runs for real, and `trusted: true`
  because this is the host's own run rather than somebody at the builder.
  """
  @spec start(String.t(), Actor.t()) :: {:ok, Atelier.Schema.Run.t()} | {:error, term()}
  def start(request, %Actor{} = actor) do
    case Atelier.composition_version(@composition_key) do
      nil ->
        {:error, :no_such_composition}

      version ->
        Atelier.start_composition(
          version,
          %{"messages" => [%{"role" => "user", "content" => request}]},
          mode: :integration,
          trusted: true,
          actor: actor,
          label: request
        )
    end
  end

  @doc "Run nodes until the composition parks at a gate, finishes, or fails."
  @spec advance(Atelier.Schema.Run.t()) ::
          {:gated, Atelier.Schema.Run.t(), map()}
          | {:done, Atelier.Schema.Run.t()}
          | {:failed, Atelier.Schema.Run.t(), map(), term()}
  def advance(run) do
    case Atelier.advance_composition(run) do
      {:advanced, run} -> advance(run)
      outcome -> outcome
    end
  end

  @doc "Record that `actor` approved `node` past its gate. `advance/1` then runs on."
  @spec approve(Atelier.Schema.Run.t(), map(), Actor.t()) ::
          {:ok, Atelier.Schema.Run.t()} | {:error, term()}
  def approve(run, node, %Actor{} = actor), do: Atelier.approve_node(run, node, actor)

  @doc """
  Every node of the composition and where the run left it: `:completed` with
  what it wrote, `:skipped` with the reason, or `:pending`.

  In the order the composition lists them, which for a graph is presentation
  only — a fan-out has no order between its branches.
  """
  @spec nodes(Atelier.Schema.Run.t()) :: [map()]
  def nodes(run) do
    execution = run.execution || %{}
    completed = execution["completed"] || %{}
    skipped = execution["skipped"] || %{}
    state = execution["state"] || %{}

    for node <- topology_nodes(Atelier.composition_version(@composition_key)) do
      id = node["id"]

      cond do
        Map.has_key?(completed, id) ->
          %{name: node["label"], status: :completed, output: written(node, state)}

        Map.has_key?(skipped, id) ->
          %{name: node["label"], status: :skipped, output: skipped[id]}

        true ->
          %{name: node["label"], status: :pending, output: nil}
      end
    end
  end

  @doc "How many times the reviewer sent the run back to Draft."
  @spec rewinds(Atelier.Schema.Run.t()) :: non_neg_integer()
  def rewinds(run), do: get_in(run.execution, ["repairs", "draft"]) || 0

  defp topology_nodes(nil), do: []
  defp topology_nodes(version), do: version.topology["nodes"] || []

  defp written(node, state) do
    node["writes"]
    |> List.wrap()
    |> Enum.map_join("\n\n", &to_string(Map.get(state, &1, "")))
  end
end
