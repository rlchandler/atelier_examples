import Config

# A runner: `config :atelier_runner`, because there is no `:atelier`
# application here to configure.
#
# The store is the runner API of `hello_agent`, beside this project — start it
# with `mix phx.server` there first. In a sandbox the URL is wherever the host
# runs (on Fly, its private address: `http://hello-agent.internal:4401/...`) and
# the key comes from a secret; see config/runtime.exs.
config :atelier_runner,
  store:
    {Atelier.Store.HTTP,
     base_url: "http://localhost:4401/atelier/api/runner", key: "hello-runner-dev-key-0123456789"},
  runtime: Atelier.Runtime.Sagents,
  # The tool's code lives where the agent runs. Its contract — the schema the
  # model sees — is in hello_agent's catalog, and arrives over the API.
  tools: [HelloRunner.Tools.Clock],
  providers: [
    grok: [
      module: LangChain.ChatModels.ChatOpenAI,
      api_key: {:system, "GROK_API_KEY"},
      endpoint: "https://api.x.ai/v1/chat/completions"
    ]
  ],
  # Every greeting is traced, and the trace lands in hello_agent's database —
  # open it in the builder there.
  capture: true,
  # What the agent does as it does it goes over hello_agent's runner socket,
  # and hello_agent's /watch/<stream> page shows it.
  stream_socket: "ws://localhost:4401/atelier/runner_socket/websocket"

import_config "#{config_env()}.exs"
