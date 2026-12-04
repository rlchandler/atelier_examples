defmodule LaunchGraph.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    # Atelier goes after the repo and the pubsub it was configured with: it
    # starts the process that drops a cached definition when one is published.
    children = [
      LaunchGraph.Repo,
      {Phoenix.PubSub, name: LaunchGraph.PubSub},
      Atelier,
      LaunchGraphWeb.Endpoint
    ]

    Supervisor.start_link(children, strategy: :one_for_one, name: LaunchGraph.Supervisor)
  end
end
