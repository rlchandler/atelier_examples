import Config

config :launch_graph, LaunchGraph.Repo,
  database: "launch_graph_test#{System.get_env("MIX_TEST_PARTITION")}",
  hostname: "localhost",
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: 5

config :launch_graph, LaunchGraphWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4432],
  secret_key_base: "launch-graph-test-only-secret-key-base-that-is-at-least-64-bytes-long-ok",
  server: false

config :atelier, allow_self_approval: true

config :logger, level: :warning
