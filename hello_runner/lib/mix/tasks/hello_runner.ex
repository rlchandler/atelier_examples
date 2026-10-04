defmodule Mix.Tasks.HelloRunner do
  @shortdoc "Greet somebody through the hello agent, from a runner with no database"
  @moduledoc """
  Runs the `hello` agent here, against `hello_agent`'s runner API.

      # in ../hello_agent
      mix phx.server

      # here
      GROK_API_KEY=... mix hello_runner Ada
      GROK_API_KEY=... mix hello_runner Ada --stream greet-ada
      # and open http://localhost:4401/watch/greet-ada to watch it arrive
  """

  use Mix.Task

  @impl true
  def run(args) do
    Mix.Task.run("app.start")
    {opts, rest, _} = OptionParser.parse(args, switches: [stream: :string])
    name = List.first(rest) || "world"

    result = HelloRunner.greet(name, stream: opts[:stream])

    # Capture is buffered, and the trace goes to hello_agent over HTTP; a task
    # that exits straight after the agent would leave it half-sent.
    Atelier.Traces.Collector.flush()
    Atelier.Stream.Remote.flush()

    case result do
      {:ok, reply} -> Mix.shell().info(reply)
      {:error, reason} -> Mix.raise("the agent failed: #{inspect(reason)}")
    end
  end
end
