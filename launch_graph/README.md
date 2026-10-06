# launch_graph

A host that runs a composition authored as a **graph** — the pattern for any
shape that is not a line. The `launch` composition turns a request into a
launch brief and an announcement through eight agents:

```
            ┌──► Audience ────────────────────────┐
            │                                     ▼
  Scope ────┼──► Risks ─────────────────────► Draft ──► Review ──► Announce
            │                                     ▲   (verify,     (approval
            └──► Classify ──(technical)──► Architecture   rewinds     gate)
                                                      to Draft)
```

What it shows, each in one place:

| Feature | Where |
|---|---|
| **Fan-out** — Audience, Risks and Classify run at once | the edges out of Scope |
| **A conditional edge** — Architecture runs only for a technical launch, and is otherwise *skipped* with a reason | `"when" => %{"key" => "track", "equals" => "technical"}` |
| **A join** — Draft waits for all three predecessors to settle, and runs if any edge into it was taken | the edges into Draft |
| **Repair in place** — a draft over 200 words goes back to Draft, told why | `verify: "short"`, `repair: %{"max" => 2}` |
| **Repair from upstream** — a REVISE verdict rewinds the run to Draft with the reviewer's notes | `verify: "ship"`, `repair: %{"max" => 2, "from" => "draft"}` |
| **A gate** — Announce waits for an approval | `gate: "approval"` |
| **An engine host** — the checks, and every node event broadcast to the page | `LaunchGraph.Host` |

| File | What it is |
|---|---|
| `priv/repo/migrations/*_import_launch.exs` | the eight agents and the graph: nodes with their own `reads`/`writes`, and edges |
| `lib/launch_graph/host.ex` | `Atelier.Engine.Host`: what `short` and `ship` mean, and `on_node/4` onto PubSub |
| `lib/launch_graph/launch.ex` | the loop — start, advance to the gate, approve, advance — and every node's status |
| `lib/launch_graph_web/live/launch_live.ex` | the page: a request in, node events as they land, the brief, an approval, the announcement |
| `test/launch_graph_test.exs` | each road through the graph, steered by the stub runtime: skipped, taken, repaired, rewound, failed |

## Run it

Postgres reachable as your local user (or `PGUSER`, `PGPASSWORD`,
`DATABASE_URL`), and a provider key — `GROK_API_KEY` in the environment, or in
a gitignored `config/dev_local.exs`:

```elixir
import Config
config :atelier, providers: [grok: [api_key: "xai-..."]]
```

```bash
mix setup
mix test           # every road through the graph, with a stub runtime
mix phx.server     # http://localhost:4431
```

At `/launch`, try "webhooks for our billing API" for a technical launch and
"a guided tour for first-time users" for one that skips Architecture. The
builder at `/atelier` shows the composition, and its traces show every node
with what it was handed and what it answered.
