import Config

config :story_driver, StoryDriver.Repo,
  database: "story_driver_test#{System.get_env("MIX_TEST_PARTITION")}",
  hostname: "localhost",
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: 5

config :story_driver, StoryDriverWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4422],
  secret_key_base: "story-driver-test-only-secret-key-base-that-is-at-least-64-bytes-long-ok",
  server: false

config :atelier, allow_self_approval: true

config :logger, level: :warning
