# story_driver

A host that runs a **composition** through `Atelier.Engine.Driver`. The
`story` composition is two agents in a chain — `Outline`, then `Write` — with
an approval gate between them. This app implements the driver's callbacks and
leaves the loop — advancing, parking at the gate, approving — to the library.

Compare it with [`story_by_hand`](../story_by_hand), which runs the same
composition with the loop written out. Read `StoryByHand.Story` and
`StoryDriver.Story` side by side: that is the whole difference.

| File | What it is |
|---|---|
| `priv/repo/migrations/*_import_story.exs` | the two agents and the chain, written out with `Atelier.Migration.import_compositions/2` |
| `lib/story_driver/story.ex` | the driver's callbacks: which run a request is, whether it was approved, what to record at the gate and the end |
| `lib/story_driver/stories.ex` | the host's record of each request — the row a real host would have — which the driver re-reads and asks about approval |
| `lib/story_driver_web/live/story_live.ex` | the page: one `drive/2` on a new request, and again after the approval |
| `config/config.exs` | one `config :atelier` block: repo, pubsub, runtime and providers |
| `lib/story_driver_web/router.ex` | `use Atelier.Router` and one `atelier "/atelier"` line |
| `lib/story_driver_web/plugs/actor.ex` | who is at the keyboard, as an `Atelier.Actor` — authentication is the host's |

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
mix phx.server     # http://localhost:4421
```

`/story` takes a topic; the driver opens the run, runs `Outline`, parks at the
gate and marks the request `awaiting_approval`. Approving calls `drive/2`
again, which sees the approval and runs to the end — the same call both times,
which is what lets a job queue retry it without knowing where the run got to.
The builder is at `/atelier`.
