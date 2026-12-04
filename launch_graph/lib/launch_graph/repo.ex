defmodule LaunchGraph.Repo do
  use Ecto.Repo, otp_app: :launch_graph, adapter: Ecto.Adapters.Postgres
end
