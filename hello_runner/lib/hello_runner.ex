defmodule HelloRunner do
  @moduledoc """
  The `hello` agent, run from a project with no database.

  Everything `HelloAgent` reads from its Repo, this reads from `hello_agent`'s
  runner API: the live definition, the tool's contract, the observability
  switches. Everything it records — the trace — lands in `hello_agent`'s
  database, where the builder shows it. The code that builds and runs the agent
  is the same code, because `Atelier.Runner` is what `Atelier` delegates to.

      iex> HelloRunner.greet("Ada")
      {:ok, "Hello Ada! It is 2026-10-02T21:30:00Z ..."}
  """

  alias LangChain.Message
  alias Sagents.Agent
  alias Sagents.Middleware
  alias Sagents.State

  @agent_key "hello"

  @doc """
  Build the `hello` agent, from the definition the host has live. `:stream`
  names a stream to send what it does to — the host's `/watch/<stream>` page
  shows it.
  """
  @spec build(String.t(), String.t(), keyword()) :: {:ok, Agent.t()} | {:error, term()}
  def build(name, conversation_id \\ "runner-#{System.unique_integer([:positive])}", opts \\ []) do
    Atelier.Runner.build_agent(@agent_key,
      agent_id: conversation_id,
      context: %{"name" => name},
      tool_context: %{conversation_id: conversation_id},
      kind: "greeting",
      replace_default_middleware: true,
      stream: Keyword.get(opts, :stream)
    )
  end

  @doc "Greet `name`, and return what the agent said. Takes `:stream`, as `build/3` does."
  @spec greet(String.t(), keyword()) :: {:ok, String.t()} | {:error, term()}
  def greet(name, opts \\ []) do
    stream = Keyword.get(opts, :stream)

    result =
      with {:ok, agent} <- build(name, "runner-#{System.unique_integer([:positive])}", opts),
           state = State.new!(%{messages: [Message.new_user!("Hi!")]}),
           {:ok, final} <- execute(agent, state) do
        {:ok, last_assistant_text(final)}
      end

    # This project ran the agent, so it closes the stream.
    if stream do
      case result do
        {:ok, _} -> Atelier.Stream.done(stream)
        {:error, reason} -> Atelier.Stream.error(stream, inspect(reason))
      end
    end

    result
  end

  defp execute(agent, state) do
    case Agent.execute(agent, state, callbacks: Middleware.collect_callbacks(agent.middleware)) do
      {:ok, final} -> {:ok, final}
      {:ok, final, _extra} -> {:ok, final}
      {:interrupt, _state, data} -> {:error, {:interrupted, data}}
      {:pause, _state} -> {:error, :paused}
      {:error, reason} -> {:error, reason}
    end
  end

  defp last_assistant_text(%State{messages: messages}) do
    messages
    |> Enum.filter(&(&1.role == :assistant))
    |> List.last()
    |> case do
      nil -> ""
      message -> text(message.content)
    end
  end

  defp text(content) when is_binary(content), do: content
  defp text(parts) when is_list(parts), do: parts |> Enum.map(&text/1) |> Enum.join()
  defp text(%{type: :text, content: content}) when is_binary(content), do: content
  defp text(_other), do: ""
end
