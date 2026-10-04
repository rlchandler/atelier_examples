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

The key in `config/config.exs` is hello_agent's dev key. In a sandbox:

```bash
ATELIER_RUNNER_URL=http://hello-agent.internal:4401/atelier/api/runner \
ATELIER_RUNNER_KEY=... \
GROK_API_KEY=... \
  mix hello_runner Ada
```

**Watch it stream.** `mix hello_runner Ada --stream greet-ada` sends what the
agent does over hello_agent's runner socket (`slipstream` is in `mix.exs`, and
`stream_socket:` in `config/config.exs`); open
http://localhost:4401/watch/greet-ada to see it arrive.

`Atelier.Store.HTTP` refuses to send its key over plain HTTP to a public host;
Fly's private addresses (`*.internal`, `*.flycast`) and localhost are fine. See
`docs/remote-runner.md` in the `atelier` repository for running on Fly.
