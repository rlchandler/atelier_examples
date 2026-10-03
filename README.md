# atelier_examples

Example hosts for [Atelier](https://github.com/rlchandler/atelier). Each
directory is its own Elixir project — its own `mix.exs`, dependencies,
database and port — showing one kind of thing a host does.

| Example | What it shows | Port |
|---|---|---|
| [`hello_agent`](hello_agent) | the smallest host: one agent, one tool, run through the framework, and the builder mounted at `/atelier` | 4401 |
| [`story_by_hand`](story_by_hand) | a two-agent composition with an approval gate, driven by the host's own loop | 4411 |
| [`story_driver`](story_driver) | the same composition, with the loop handed to `Atelier.Engine.Driver` | 4421 |
| [`hello_runner`](hello_runner) | `hello_agent`'s agent run from a project with no database, through hello_agent's runner API — the shape of a runner in a sandbox | — |

Start with `hello_agent`. The two story examples are a pair: same composition,
same page, and the difference between them is who owns the loop. `hello_runner`
needs `hello_agent` running beside it.

```bash
cd hello_agent      # or story_by_hand, story_driver
mix setup && mix test
```

CI runs every example's suite against the packages' matching branches — or
`main` where a package has none — with warnings as errors and formatting
checked.

The Atelier packages come in as git dependencies by default. To run an example
against the checkouts beside this repository instead, set `ATELIER_DEPS=path`.
