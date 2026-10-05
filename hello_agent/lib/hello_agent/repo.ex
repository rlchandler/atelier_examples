defmodule HelloAgent.Repo do
  @moduledoc """
  Postgres by default. `ATELIER_DB=sqlite` runs the same app on a SQLite file —
  no database server — which is all a host does to use Atelier on SQLite: pick
  the adapter, and configure it as `config/sqlite.exs` does.
  """

  @adapter if System.get_env("ATELIER_DB") == "sqlite",
             do: Ecto.Adapters.SQLite3,
             else: Ecto.Adapters.Postgres

  use Ecto.Repo, otp_app: :hello_agent, adapter: @adapter
end
