import Config

config :launch_graph, ecto_repos: [LaunchGraph.Repo]

config :launch_graph, LaunchGraphWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [formats: [html: LaunchGraphWeb.ErrorHTML], layout: false],
  pubsub_server: LaunchGraph.PubSub,
  live_view: [signing_salt: "launch-graph"]

# The builder's pages load this app's LiveView client, built by esbuild from
# `assets/js/app.js`. The client has to match this app's phoenix_live_view, so
# the library does not ship one.
config :esbuild,
  version: "0.25.4",
  launch_graph: [
    args: ~w(js/app.js --bundle --target=es2022 --outdir=../priv/static/assets/js),
    cd: Path.expand("../assets", __DIR__),
    env: %{"NODE_PATH" => Path.expand("../deps", __DIR__)}
  ]

# Everything Atelier needs, in one block. No tools: the launch's agents only
# write, so there is nothing to list. `engine_host` is what the composition's
# `verify` names are checked against, and what hears about every node.
config :atelier,
  repo: LaunchGraph.Repo,
  pubsub: LaunchGraph.PubSub,
  runtime: Atelier.Runtime.Sagents,
  engine_host: LaunchGraph.Host,
  providers: [
    # OpenAI-compatible at x.ai. The key comes from the environment, or from
    # config/dev_local.exs in development — see config/dev.exs.
    grok: [
      module: LangChain.ChatModels.ChatOpenAI,
      api_key: {:system, "GROK_API_KEY"},
      endpoint: "https://api.x.ai/v1/chat/completions"
    ],
    anthropic: [
      module: LangChain.ChatModels.ChatAnthropic,
      api_key: {:system, "ANTHROPIC_API_KEY"}
    ],
    # A local model, if you would rather not spend: change the agent's provider
    # in the migration and run `ollama pull llama3.2` first.
    ollama: [module: LangChain.ChatModels.ChatOllamaAI]
  ],
  # Where the builder's layout finds the client bundle, resolved through the
  # endpoint so a digested path works in production.
  endpoint: LaunchGraphWeb.Endpoint,
  live_socket_js: "/assets/js/app.js"

import_config "#{config_env()}.exs"
