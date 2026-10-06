defmodule LaunchGraphWeb.LaunchLive do
  @moduledoc """
  Run the `launch` composition from the browser, and watch it.

  A request goes in. While the run advances, `LaunchGraph.Host` broadcasts
  every node event on the run's topic and this page lists them as they land —
  three nodes starting at once, Architecture skipped or not, Draft repairing,
  Review sending the run back. When the run parks at the Announce gate the
  page shows every node and where it got to, and an approval runs the last
  node.
  """

  use Phoenix.LiveView

  alias LaunchGraph.{Host, Launch}

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     assign(socket,
       page_title: "launch",
       actor: Atelier.Actor.new("developer", permissions: Atelier.Actor.permissions()),
       request: "",
       run: nil,
       nodes: [],
       events: [],
       gated_node: nil,
       state: :idle,
       error: nil
     )}
  end

  @impl true
  def handle_event("start", %{"request" => request}, socket) do
    request = String.trim(request)

    cond do
      request == "" or socket.assigns.state in [:running, :announcing] ->
        {:noreply, socket}

      true ->
        case Launch.start(request, socket.assigns.actor) do
          {:ok, run} ->
            # Subscribed before the first node runs, so no event is missed.
            if connected?(socket),
              do: Phoenix.PubSub.subscribe(LaunchGraph.PubSub, Host.topic(run.id))

            {:noreply,
             socket
             |> assign(
               request: request,
               run: run,
               nodes: [],
               events: [],
               error: nil,
               state: :running
             )
             |> start_async(:advance, fn -> Launch.advance(run) end)}

          {:error, reason} ->
            {:noreply, assign(socket, state: :failed, error: inspect(reason))}
        end
    end
  end

  def handle_event("approve", _params, %{assigns: %{run: run, actor: actor}} = socket)
      when not is_nil(run) do
    node = socket.assigns.gated_node

    {:noreply,
     socket
     |> assign(state: :announcing, error: nil)
     |> start_async(:advance, fn ->
       with {:ok, run} <- Launch.approve(run, node, actor), do: Launch.advance(run)
     end)}
  end

  @impl true
  def handle_info({:node, event, label, payload}, socket),
    do: {:noreply, update(socket, :events, &(&1 ++ [describe(event, label, payload)]))}

  @impl true
  def handle_async(:advance, {:ok, outcome}, socket) do
    socket =
      case outcome do
        {:gated, run, node} ->
          assign(socket, run: run, nodes: Launch.nodes(run), gated_node: node, state: :gated)

        {:done, run} ->
          assign(socket, run: run, nodes: Launch.nodes(run), state: :done)

        {:failed, run, node, reason} ->
          failed(socket, run, "#{node["label"]}: #{inspect(reason)}")

        {:error, reason} ->
          failed(socket, socket.assigns.run, inspect(reason))
      end

    {:noreply, socket}
  end

  def handle_async(:advance, {:exit, reason}, socket),
    do: {:noreply, failed(socket, socket.assigns.run, "the run crashed: #{inspect(reason)}")}

  defp failed(socket, run, message) do
    run = if run, do: Atelier.run(run.id) || run, else: run
    nodes = if run, do: Launch.nodes(run), else: []
    assign(socket, run: run, nodes: nodes, state: :failed, error: message)
  end

  defp describe(:repairing, label, %{attempt: attempt}),
    do: "#{label} — repairing, attempt #{attempt}"

  defp describe(event, label, _payload), do: "#{label} — #{event}"

  @impl true
  def render(assigns) do
    ~H"""
    <main>
      <nav class="meta">
        <b>Launch</b> · <a href="/atelier">Builder</a>
      </nav>
      <h1>launch</h1>
      <p class="meta">
        An eight-node graph: scope a launch, research its audience and risks in parallel,
        add architecture notes only for a technical launch, draft, review until the reviewer
        says ship, then — once you approve — announce.
      </p>

      <form phx-submit="start">
        <input type="text" name="request" value={@request} placeholder="What is launching?" autocomplete="off" />
        <button type="submit" disabled={@state in [:running, :announcing]}>
          {if @state == :running, do: "Working…", else: "Write the brief"}
        </button>
      </form>

      <ol :if={@events != []} class="events">
        <li :for={event <- @events}>{event}</li>
      </ol>

      <section :for={node <- @nodes} class={"reply #{node.status}"}>
        <div class="meta">{node.name} · {node.status}</div>
        <div :if={node.output} class="text">{node.output}</div>
      </section>

      <div :if={@state == :gated} class="reply gate">
        <p class="meta">The reviewer said ship. The run is parked at <code>Announce</code>.</p>
        <button phx-click="approve">Approve the brief and announce it</button>
      </div>

      <p :if={@state == :announcing} class="meta">Announcing…</p>
      <div :if={@error} class="reply error">{@error}</div>

      <p :if={@run && @state in [:done, :failed]} class="meta">
        <a href="/atelier/traces">Every node, with what it was handed and what it answered</a>
      </p>
    </main>
    """
  end
end
