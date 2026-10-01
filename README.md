# atelier_examples

Example hosts for [Atelier](https://github.com/rlchandler/atelier). Each one
is a complete app with its own `mix.exs` and database.

| Example | What it shows |
|---|---|
| [`hello_agent`](hello_agent) | the smallest host: one agent, one tool, one composition run by hand and by `Atelier.Engine.Driver`, and the builder mounted at `/atelier` |

The Atelier packages come in as git dependencies by default. To run an example
against the checkouts beside this repository instead, set `ATELIER_DEPS=path`:

```bash
git clone https://github.com/rlchandler/atelier_examples
cd atelier_examples/hello_agent
mix setup && mix test
```
