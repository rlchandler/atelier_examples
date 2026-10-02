# story_by_hand

A host that runs a **composition** with its own loop. The `story` composition
is two agents in a chain — `Outline`, then `Write` — with an approval gate
between them. This app opens a run, advances it to the gate, records the
approval, and advances it to the end, calling the library at each step.

Compare it with [`story_driver`](../story_driver), which runs the same
composition with the loop handed to `Atelier.Engine.Driver`.

| File | What it is |
|---|---|
| `priv/repo/migrations/*_import_story.exs` | the two agents and the chain, written out with `Atelier.Migration.import_compositions/2` |
| `lib/story_by_hand/story.ex` | the loop: start, advance to the gate, approve, advance to the end |
| `lib/story_by_hand_web/live/story_live.ex` | the page that runs it: a topic in, an outline, an approval, a story |
| `config/config.exs` | one `config :atelier` block: repo, pubsub, runtime and providers |
| `lib/story_by_hand_web/router.ex` | `use Atelier.Router` and one `atelier "/atelier"` line |
| `lib/story_by_hand_web/plugs/actor.ex` | who is at the keyboard, as an `Atelier.Actor` — authentication is the host's |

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
mix test           # proves the wiring with a stub runtime, no provider
mix phx.server     # http://localhost:4411
```

`/story` takes a topic, runs `Outline`, and parks at the `Write` node's gate
until you approve. The finished run links to the builder's traces, showing
each node, what it was handed, and what it answered. The builder is at
`/atelier`.
