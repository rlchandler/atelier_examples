import Config

config :story_by_hand, StoryByHand.Repo,
  database: "story_by_hand_dev",
  hostname: "localhost",
  pool_size: 5

config :story_by_hand, StoryByHandWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: String.to_integer(System.get_env("PORT") || "4411")],
  check_origin: false,
  debug_errors: true,
  secret_key_base: "story-by-hand-dev-only-secret-key-base-that-is-at-least-64-bytes-long-ok",
  watchers: [
    esbuild: {Esbuild, :install_and_run, [:story_by_hand, ~w(--sourcemap=inline --watch)]}
  ]

# One developer, driving a change end to end: approve your own request. Never
# in a deployed environment — the review gate is the point.
config :atelier, allow_self_approval: true

# Record traces, so each node of a story run shows up in the builder.
config :atelier, capture: true

config :logger, level: :info

# Local credentials, kept out of the repository. Optional: without the file
# the providers read their keys from the environment.
if File.exists?(Path.expand("dev_local.exs", __DIR__)), do: import_config("dev_local.exs")
