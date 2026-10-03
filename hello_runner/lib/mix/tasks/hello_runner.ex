defmodule Mix.Tasks.HelloRunner do
  @shortdoc "Greet somebody through the hello agent, from a runner with no database"
  @moduledoc """
  Runs the `hello` agent here, against `hello_agent`'s runner API.

      # in ../hello_agent
      mix phx.server

      # here
      GROK_API_KEY=... mix hello_runner Ada
  """

  use Mix.Task

  @impl true
  def run(args) do
    Mix.Task.run("app.start")
    name = List.first(args) || "world"

    result = HelloRunner.greet(name)

    # Capture is buffered, and the trace goes to hello_agent over HTTP; a task
    # that exits straight after the agent would leave it half-sent.
    Atelier.Traces.Collector.flush()

    case result do
      {:ok, reply} -> Mix.shell().info(reply)
      {:error, reason} -> Mix.raise("the agent failed: #{inspect(reason)}")
    end
  end
end
