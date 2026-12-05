# Atelier examples

**Complete, tested example applications for
[Atelier](https://github.com/rlchandler/atelier)**, a library for versioned
agent definitions in Elixir. Atelier stores an AI agent's prompt, tools and
model as data, so you can edit a prompt in the browser, test it, have someone
review the change, publish it without a deploy and roll it back.

Each directory here is its own Phoenix application, with its own `mix.exs`,
database and port. Each one shows one thing a host application does, with as
little code as possible.

## What is here

| Example | What it shows | Port |
|---|---|---|
| [`hello_agent`](hello_agent) | **Start here.** The smallest host: one agent, one tool, run through Sagents, with the builder UI mounted at `/atelier` | 4401 |
| [`story_by_hand`](story_by_hand) | A two-agent composition with an approval gate, driven by the host's own loop | 4411 |
| [`story_driver`](story_driver) | The same composition, with the loop handed to `Atelier.Engine.Driver` | 4421 |
| [`launch_graph`](launch_graph) | An eight-agent graph: fan-out, a conditional branch, a join, repair in place and from upstream, an approval gate, and an engine host streaming node events | 4431 |
| [`hello_runner`](hello_runner) | `hello_agent`'s agent run from a project with no database, through `hello_agent`'s runner API: the shape of a runner in a sandbox | none |

The two story examples are a pair. They have the same composition and the same
page, and the only difference is who owns the loop. `launch_graph` is the same
loop as `story_by_hand` over a shape that is not a line. `hello_runner` needs
`hello_agent` running beside it.

This is the builder as `hello_agent` serves it, at `http://localhost:4401/atelier`:

![The hello agent's page in the builder, showing its live version, model, tools and system prompt](docs/images/agent.png)

Editing the prompt opens a draft, and publishing it goes through a change
request:

![A change request showing a two-line prompt diff and its evidence](docs/images/change-request.png)

`story_driver`'s composition, two agents with an approval gate between them:

![The story composition: an outline node and a write node with an approval gate](docs/images/composition.png)

## Installation

You need:

- Elixir 1.15 or later (the pinned toolchain is in `.tool-versions`)
- Postgres, reachable as your local user or through `PGUSER`, `PGPASSWORD` or
  `DATABASE_URL`. `hello_agent` can also run on SQLite with `ATELIER_DB=sqlite`.
- An API key for a model provider, to make real agent calls. The test suites
  run without one.

```bash
git clone https://github.com/rlchandler/atelier_examples.git
cd atelier_examples/hello_agent
mix setup
mix test
```

## Usage

Each example's README says what to look at and how to run it. For `hello_agent`:

```bash
cd hello_agent
export GROK_API_KEY=xai-...   # or put it in config/dev_local.exs (gitignored)
mix phx.server                # http://localhost:4401
mix hello Ada                 # run the agent from the shell
```

Open `http://localhost:4401/greet` to run the agent, and
`http://localhost:4401/atelier` for the builder. From there, open the `hello`
agent, start a draft, edit the prompt, run it against a fixture, and publish it
through a change request.

![The draft editor with an edited system prompt](docs/images/draft.png)

What a host writes to get there is small. Configuration is one block:

```elixir
# hello_agent/config/config.exs
config :atelier,
  repo: HelloAgent.Repo,
  pubsub: HelloAgent.PubSub,
  runtime: Atelier.Runtime.Sagents,
  providers: [
    grok: [
      module: LangChain.ChatModels.ChatOpenAI,
      api_key: {:system, "GROK_API_KEY"},
      endpoint: "https://api.x.ai/v1/chat/completions"
    ]
  ],
  tools: [HelloAgent.Tools.Clock],
  endpoint: HelloAgentWeb.Endpoint,
  live_socket_js: "/assets/js/app.js"
```

Running the agent is a lookup by key. The prompt, model and tools come from the
live published version:

```elixir
# hello_agent/lib/hello_agent.ex
{:ok, agent} =
  Atelier.build_agent("hello",
    agent_id: conversation_id,
    context: %{"name" => name},
    replace_default_middleware: true
  )
```

The builder is two lines in the router:

```elixir
# hello_agent/lib/hello_agent_web/router.ex
use Atelier.Router

scope "/" do
  pipe_through(:browser)
  atelier("/atelier")
end
```

The packages come in as git dependencies by default. To run an example against
local checkouts of the Atelier packages next to this repository, set
`ATELIER_DEPS=path`.

## Contributing

Contributions are welcome, including new examples. A good example shows one
thing a host does, with the least code that does it, and has tests. For anything
larger than a small fix, please open an issue first.

Before opening a pull request, run the example's suite with warnings as errors
and formatting checked, as CI does:

```bash
cd hello_agent   # or the example you changed
mix compile --warnings-as-errors
mix format --check-formatted
mix test
```

CI runs every example's suite against the Atelier packages' branches with the
same name as yours, or `main` where a package has none. So if your example needs
a library change, use the same branch name in both repositories. See
[Contributing](https://github.com/rlchandler/atelier#contributing) in the main
README for the full workflow.

## License

Licensed under the [Apache License, Version 2.0](https://github.com/rlchandler/atelier_examples/blob/main/LICENSE).

Unless you explicitly state otherwise, any contribution you intentionally submit
for inclusion in this work is licensed as above, without any additional terms or
conditions.
