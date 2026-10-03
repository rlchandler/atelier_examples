defmodule HelloRunner.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    # No repo, no pubsub: `Atelier.Runner` is the whole of what this needs —
    # the trace Collector, the observability sync, the file uploader, and the
    # cache of what it read from the runner API.
    children = [Atelier.Runner]

    Supervisor.start_link(children, strategy: :one_for_one, name: HelloRunner.Supervisor)
  end
end
