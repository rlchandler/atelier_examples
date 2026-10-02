defmodule StoryDriver.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    # Atelier goes after the repo and the pubsub it was configured with: it
    # starts the process that drops a cached definition when one is published.
    children = [
      StoryDriver.Repo,
      {Phoenix.PubSub, name: StoryDriver.PubSub},
      Atelier,
      # The host's own record of story requests, which the driver reads.
      StoryDriver.Stories,
      StoryDriverWeb.Endpoint
    ]

    Supervisor.start_link(children, strategy: :one_for_one, name: StoryDriver.Supervisor)
  end
end
