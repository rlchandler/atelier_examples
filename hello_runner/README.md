# hello_runner

`hello_agent`'s agent, run from a project with **no database**. This is the
shape of a runner in a sandbox — a Fly sprite, a CI box — that cannot reach the
host's Postgres and talks to the host's runner API instead.

| File | What it is |
|---|---|
| `mix.exs` | `atelier_runner` and `atelier_sagents`. No `atelier`, no `ecto_sql`, no Postgres driver |
| `config/config.exs` | `config :atelier_runner`: the store is `Atelier.Store.HTTP` at hello_agent's runner API, plus the runtime, the tool list and the provider |
| `config/runtime.exs` | in a sandbox, the URL and key from the environment |
| `lib/hello_runner/application.ex` | `Atelier.Runner` in the supervision tree — nothing else |
| `lib/hello_runner/tools/clock.ex` | the tool's code, which lives where the agent runs |
| `lib/hello_runner.ex` | build the agent by key and run it — the same code as `HelloAgent`, through `Atelier.Runner` |

What comes over the runner API: the live definition, the tool's contract, the
observability switches. What goes back: the trace, and any run or suite this
records. Open the trace in hello_agent's builder.

## Run it

```bash
# 1. the host, with its runner API mounted at /atelier/api/runner
cd ../hello_agent && mix setup && mix phx.server

# 2. here
mix deps.get
mix test                              # no host, no key: the API is stubbed
GROK_API_KEY=... mix hello_runner Ada # against the running host
```

The runner reads its own provider key, not hello_agent's. Set `GROK_API_KEY`,
or put it in a gitignored `config/dev_local.exs` — under `:atelier_runner`,
since there is no `:atelier` here:

```elixir
import Config
config :atelier_runner, providers: [grok: [api_key: "xai-..."]]
```

## Watch it run

With hello_agent running on 4401, two windows show the whole arrangement:

1. Open http://localhost:4401/watch/greet-ada. It waits for the stream.
2. Here, run the agent and name the stream:

   ```bash
   mix hello_runner Ada --stream greet-ada
   ```

What the agent does arrives on the watch page as it does it, over
hello_agent's runner socket (`slipstream` is in `mix.exs`, and
`stream_socket:` in `config/config.exs`), and the greeting prints here. Then
open the builder at http://localhost:4401/atelier: the `hello` agent's trace
is there, in a database this project never touched.

To show who decides what the agent is, edit the agent's prompt in the builder,
publish it, and run again with a new stream name. The runner picks up the new
live version; nothing here is redeployed.

## In a sandbox

The key in `config/config.exs` is hello_agent's dev key. In a sandbox, the
host's address, the key it gave this pool of runners, and its socket come from
the environment:

```bash
ATELIER_RUNNER_URL=http://hello-agent.internal:4401/atelier/api/runner \
ATELIER_RUNNER_KEY=... \
ATELIER_RUNNER_SOCKET=ws://hello-agent.internal:4401/atelier/runner_socket/websocket \
GROK_API_KEY=... \
  mix hello_runner Ada
```

`Atelier.Store.HTTP` refuses to send its key over plain HTTP to a public host;
Fly's private addresses (`*.internal`, `*.flycast`) and localhost are fine. See
`docs/remote-runner.md` in the `atelier` repository for running on Fly.
