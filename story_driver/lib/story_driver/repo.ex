defmodule StoryDriver.Repo do
  use Ecto.Repo, otp_app: :story_driver, adapter: Ecto.Adapters.Postgres
end
