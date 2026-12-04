defmodule LaunchGraph.Host do
  @moduledoc """
  What this app adds inside each node of the `launch` composition, as an
  `Atelier.Engine.Host`.

  Two things only the host knows:

    * **Whether an answer is good enough.** The composition names the checks —
      `short` on Draft, `ship` on Review — and this module says what they
      mean. An `{:error, text}` sends the node back with the text as its
      repair note, so the text says what to fix.
    * **That something happened.** Every node event is broadcast on the run's
      topic, which is how the page shows nodes starting, finishing, being
      skipped and repairing while the run is still going.

  What it may not do is route. Whether Architecture runs is the composition's
  decision, made by the edge out of Classify; a host that could override it
  would make the versioned composition no longer the thing that ran.
  """

  @behaviour Atelier.Engine.Host

  @max_words 200

  @doc "The topic a run's node events arrive on."
  def topic(run_id), do: "launch:" <> run_id

  @impl true
  def verifications do
    [
      %{name: "short", description: "the brief is at most #{@max_words} words"},
      %{name: "ship", description: "the reviewer's verdict is SHIP"}
    ]
  end

  @impl true
  def verify(_run, _node, "short", answer) do
    case answer |> text() |> String.split(~r/\s+/, trim: true) |> length() do
      words when words <= @max_words -> :ok
      words -> {:error, "The brief is #{words} words. Cut it to at most #{@max_words}."}
    end
  end

  def verify(_run, _node, "ship", answer) do
    case answer |> text() |> String.trim() do
      "SHIP" <> _ -> :ok
      verdict -> {:error, "The reviewer asked for changes:\n" <> verdict}
    end
  end

  @impl true
  def on_node(event, run, node, payload) do
    Phoenix.PubSub.broadcast(
      LaunchGraph.PubSub,
      topic(run.id),
      {:node, event, node["label"], Map.take(payload, [:attempt, :reason])}
    )
  end

  defp text(answer) when is_binary(answer), do: answer
  defp text(answer), do: inspect(answer)
end
