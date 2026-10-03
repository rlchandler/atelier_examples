defmodule StoryByHand.Repo.Migrations.AtelierV25 do
  @moduledoc """
  Upgrade Atelier's schema to v25: what running agents somewhere other than
  this database needs — optimistic locking on runs, the runner key a record
  arrived under, and the tables for files a runner uploads.

  One more three-line migration, which is how every upgrade of the library's
  schema arrives. See `Atelier.Migration`.
  """

  use Ecto.Migration

  def up, do: Atelier.migrate(to: 25)
  def down, do: Atelier.migrate(down_to: 1)
end
