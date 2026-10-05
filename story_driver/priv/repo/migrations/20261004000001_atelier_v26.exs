defmodule StoryDriver.Repo.Migrations.AtelierV26 do
  @moduledoc """
  Upgrade Atelier's schema to v26: the applied version is recorded in a table,
  `atelier_schema`, rather than a Postgres table comment — one mechanism on
  Postgres and SQLite. See `Atelier.Migration`.
  """

  use Ecto.Migration

  def up, do: Atelier.migrate(to: 26)
  def down, do: Atelier.migrate(down_to: 25)
end
