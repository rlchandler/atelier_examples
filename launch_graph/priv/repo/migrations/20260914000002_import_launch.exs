defmodule LaunchGraph.Repo.Migrations.ImportLaunch do
  @moduledoc """
  The `launch` composition and its eight agents, imported once.

  A graph rather than a chain, because the arrangement is not a line:

                ┌──► Audience ────────────────────────┐
                │                                     ▼
      Scope ────┼──► Risks ─────────────────────► Draft ──► Review ──► Announce
                │                                     ▲   (verify,     (approval
                └──► Classify ──(technical)──► Architecture   rewinds     gate)
                                                          to Draft)

    * **Fan-out.** Audience, Risks and Classify all read only the scope, so
      they run at once.
    * **A conditional edge.** Architecture runs only when Classify answered
      `technical`. Otherwise it is skipped — recorded with a reason, not left
      pending — and the run carries on without it.
    * **A join.** Draft has three edges in. It waits until all three
      predecessors are settled, and needs only one of them to have been taken.
    * **Repair in place.** Draft names the `short` check; a draft over the
      limit goes back to the same node with the reason, up to twice.
    * **Repair from upstream.** Review names the `ship` check, and a verdict
      of anything but SHIP sends the run back to Draft — Draft and everything
      after it go again, with the reviewer's notes under `repair`.
    * **A gate.** Announce does not run until somebody approves it.

  Every node declares its own `reads` and `writes`, because a graph infers
  nothing. Draft reads `repair`, which nothing writes — the engine does, on a
  rewind — so the composition declares it as supplied.
  """

  use Ecto.Migration

  alias Atelier.Migration

  @composition_key "launch"
  @model %{"provider" => "grok", "model" => "grok-3"}

  @agents [
    {"launch:scope", "Launch scope",
     """
     You scope product launches. You are given a request for a launch brief.
     Restate what is being launched, for whom, and why it matters, in at most
     four sentences. No headings.
     """},
    {"launch:audience", "Launch audience",
     """
     You are given the scope of a product launch. Name the two or three
     audiences it matters to most and, for each, one sentence on what they
     will care about. A short list, nothing else.
     """},
    {"launch:risks", "Launch risks",
     """
     You are given the scope of a product launch. List the three biggest risks
     to it landing well — adoption, support load, reputation, anything — one
     line each, most serious first.
     """},
    {"launch:classify", "Launch classifier",
     """
     You are given the scope of a product launch. Answer with exactly one word:
     technical, if the people adopting it are developers or it changes an API,
     an SDK, or an integration; general otherwise. No punctuation.
     """},
    {"launch:architecture", "Launch architecture notes",
     """
     You are given the scope of a technical product launch. In at most five
     lines, say what changes for developers: the APIs, migrations, limits or
     deprecations they need to know about.
     """},
    {"launch:draft", "Launch brief writer",
     """
     You write launch briefs. You are given the scope, the audiences, the
     risks, and — for a technical launch — architecture notes. Write a brief of
     at most 200 words: what is launching, who it is for, what to watch out
     for. If you are also given a repair note, it says what was wrong with
     your last draft; fix exactly that.
     """},
    {"launch:review", "Launch brief reviewer",
     """
     You review launch briefs. Answer SHIP on the first line if the brief is
     accurate, names its audience, and addresses its biggest risk. Otherwise
     answer REVISE on the first line, followed by at most three lines saying
     what to change.
     """},
    {"launch:announce", "Launch announcement",
     """
     You are given an approved launch brief. Write the announcement: a title
     line, then two short paragraphs for the people it is for. No marketing
     superlatives.
     """}
  ]

  def up do
    Migration.import_definitions(
      for {key, name, prompt} <- @agents do
        %{agent_key: key, name: name, description: name, system_prompt: prompt, model: @model}
      end
    )

    Migration.import_compositions([
      %{
        key: @composition_key,
        name: "Launch brief",
        description:
          "Scope a launch, research it in parallel, draft, review until it ships, then announce.",
        pattern: "graph",
        supplied: ["messages", "repair"],
        authored: %{
          "nodes" => [
            node("scope", "Scope", ["messages"], "scope"),
            node("audience", "Audience", ["scope"], "audience"),
            node("risks", "Risks", ["scope"], "risks"),
            node("classify", "Classify", ["scope"], "track"),
            node("architecture", "Architecture", ["scope"], "architecture"),
            node("draft", "Draft", ~w(scope audience risks architecture repair), "draft",
              verify: "short",
              repair: %{"max" => 2}
            ),
            node("review", "Review", ["draft"], "review",
              verify: "ship",
              repair: %{"max" => 2, "from" => "draft"}
            ),
            node("announce", "Announce", ["draft"], "announcement", gate: "approval")
          ],
          "edges" => [
            %{"from" => "scope", "to" => "audience"},
            %{"from" => "scope", "to" => "risks"},
            %{"from" => "scope", "to" => "classify"},
            %{
              "from" => "classify",
              "to" => "architecture",
              "when" => %{"key" => "track", "equals" => "technical"}
            },
            %{"from" => "audience", "to" => "draft"},
            %{"from" => "risks", "to" => "draft"},
            %{"from" => "architecture", "to" => "draft"},
            %{"from" => "draft", "to" => "review"},
            %{"from" => "review", "to" => "announce"}
          ]
        }
      }
    ])
  end

  def down do
    Migration.remove_compositions([@composition_key])
    Migration.remove_definitions(Enum.map(@agents, &elem(&1, 0)))
  end

  defp node(id, label, reads, writes, opts \\ []) do
    %{
      "id" => id,
      "label" => label,
      "agent_key" => "launch:#{id}",
      "reads" => reads,
      "writes" => [writes]
    }
    |> Map.merge(Map.new(opts, fn {k, v} -> {to_string(k), v} end))
  end
end
