defmodule LaunchGraph.Repo.Migrations.AddAtelier do
  @moduledoc """
  Atelier's tables, at the schema version this example was written against.
  A host starting fresh migrates straight there; a later upgrade is one more
  migration naming the next version. See `Atelier.Migration`.
  """

  use Ecto.Migration

  def up, do: Atelier.migrate(to: 26)
  def down, do: Atelier.migrate(down_to: 0)
end
