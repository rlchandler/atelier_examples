defmodule HelloRunner.MixProject do
  use Mix.Project

  def project do
    [
      app: :hello_runner,
      version: "0.1.0",
      elixir: "~> 1.15",
      start_permanent: Mix.env() == :prod,
      elixirc_options: [warnings_as_errors: true],
      deps: deps()
    ]
  end

  def application do
    [
      mod: {HelloRunner.Application, []},
      extra_applications: [:logger]
    ]
  end

  # What a sandbox installs: the runner and the adapter. No `atelier`, no
  # `ecto_sql`, no Postgres driver — this project has no database to talk to,
  # and the dependency tree says so.
  defp deps do
    [
      sibling(:atelier_runner),
      sibling(:atelier_sagents),
      # LangChain 0.14.4 drops streamed answer text from reasoning models that
      # leave `reasoning_content` off answer chunks, or send it beside the
      # first of them — both of which Grok does. A fork carries the fixes until
      # a release does (brainlid/langchain#651, and one more commit on top).
      {:langchain, github: "rlchandler/langchain", branch: "atelier-patches", override: true},
      # The channel client a runner streams over. Optional in atelier_runner, so
      # a runner that streams says so by installing it.
      {:slipstream, "~> 1.2"},
      # Its suite answers as the runner API would, without a server.
      {:plug, "~> 1.15", only: :test}
    ]
  end

  # The same variable the packages read:
  #
  #   ATELIER_DEPS=hex    a version requirement, as a real host would write it
  #   ATELIER_DEPS=path   the checkouts beside this repository
  #   unset               git
  defp sibling(app) do
    case System.get_env("ATELIER_DEPS") do
      "hex" -> {app, "~> 0.1.0-dev"}
      "path" -> {app, path: "../../#{app}", override: true}
      _ -> {app, github: "rlchandler/#{app}", override: true}
    end
  end
end
