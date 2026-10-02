defmodule StoryByHand.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    # Atelier goes after the repo and the pubsub it was configured with: it
    # starts the process that drops a cached definition when one is published.
    children = [
      StoryByHand.Repo,
      {Phoenix.PubSub, name: StoryByHand.PubSub},
      Atelier,
      StoryByHandWeb.Endpoint
    ]

    Supervisor.start_link(children, strategy: :one_for_one, name: StoryByHand.Supervisor)
  end
end
