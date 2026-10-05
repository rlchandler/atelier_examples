defmodule HelloAgent.MixProject do
  use Mix.Project

  def project do
    [
      app: :hello_agent,
      version: "0.1.0",
      elixir: "~> 1.15",
      # Each database its own build: the Repo's adapter is chosen at compile time.
      build_path:
        if(System.get_env("ATELIER_DB") == "sqlite", do: "_build/sqlite", else: "_build"),
      start_permanent: Mix.env() == :prod,
      elixirc_options: [warnings_as_errors: true],
      deps: deps(),
      aliases: aliases()
    ]
  end

  def application do
    [
      mod: {HelloAgent.Application, []},
      extra_applications: [:logger]
    ]
  end

  # Atelier as a host takes it: the control plane, the adapter that runs agents,
  # and the builder's screens. Three packages rather than one, because a host
  # that wanted only the first would take only the first.
  #
  # `atelier_spec`, `sagents` and `langchain` arrive with the packages that need
  # them, so this list does not name them.
  defp deps do
    [
      # Sibling repositories, named the way the packages name each other — see
      # `sibling/1`. Somebody copying this example into their own app replaces
      # all three with the version requirements the README lists.
      sibling(:atelier),
      sibling(:atelier_web),
      sibling(:atelier_sagents),
      # LangChain 0.14.4 drops streamed answer text from reasoning models that
      # leave `reasoning_content` off answer chunks, or send it beside the
      # first of them — both of which Grok does. A fork carries the fixes until
      # a release does (brainlid/langchain#651, and one more commit on top).
      {:langchain, github: "rlchandler/langchain", branch: "atelier-patches", override: true},
      {:ecto_sql, "~> 3.10"},
      {:postgrex, ">= 0.0.0"},
      # For `ATELIER_DB=sqlite`. A host on SQLite takes this instead of postgrex.
      {:ecto_sqlite3, "~> 0.25"},
      {:phoenix_pubsub, "~> 2.1"},
      # The web layer. The builder's screens are LiveViews mounted in this
      # app's router, served by this app's endpoint, driven by this app's
      # LiveView client bundle — which is what esbuild is here to build.
      {:phoenix, "~> 1.7"},
      {:phoenix_html, "~> 4.0"},
      {:phoenix_live_view, "~> 1.0"},
      {:bandit, "~> 1.0"},
      {:esbuild, "~> 0.10", runtime: Mix.env() == :dev},
      # LiveView tests parse rendered HTML with it.
      {:lazy_html, ">= 0.1.0", only: :test}
    ]
  end

  # The same variable the packages read:
  #
  #   ATELIER_DEPS=hex    a version requirement, as a real host would write it
  #   ATELIER_DEPS=path   the checkouts beside this repository, for working on
  #                       a package and the example at once
  #   unset               git
  defp sibling(app) do
    case System.get_env("ATELIER_DEPS") do
      "hex" -> {app, "~> 0.1.0-dev"}
      "path" -> {app, path: "../../#{app}", override: true}
      _ -> {app, github: "rlchandler/#{app}", override: true}
    end
  end

  defp aliases do
    [
      setup: ["deps.get", "ecto.setup", "assets.setup", "assets.build"],
      "ecto.setup": ["ecto.create", "ecto.migrate"],
      "ecto.reset": ["ecto.drop", "ecto.setup"],
      "assets.setup": ["esbuild.install --if-missing"],
      "assets.build": ["esbuild hello_agent"],
      test: ["ecto.create --quiet", "ecto.migrate --quiet", "test"]
    ]
  end
end
