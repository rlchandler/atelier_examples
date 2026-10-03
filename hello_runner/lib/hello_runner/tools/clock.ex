defmodule HelloRunner.Tools.Clock do
  @moduledoc """
  The one tool: what time it is.

  The same tool as `hello_agent`'s, because a runner runs the tool where the
  agent runs. The contract — the name and the schema the model sees — is in
  hello_agent's catalog and arrives over the runner API; this is the code.
  `inputs/0` and `output/0` say what this code reads and returns, and the
  library checks that against the contract.
  """

  @behaviour Atelier.Tool

  @impl true
  def name, do: "clock"

  @impl true
  def inputs, do: []

  @impl true
  def output, do: %{"type" => "string", "description" => "The current UTC time, ISO 8601."}

  @impl true
  def run(_args, _context) do
    {:ok, DateTime.utc_now() |> DateTime.truncate(:second) |> DateTime.to_iso8601()}
  end
end
