defmodule HelloAgentWeb.WatchLive do
  @moduledoc """
  Watch any stream: `/watch/greet-ada` shows what is streamed under that name,
  as it arrives — from this app's own runs, or from `hello_runner` streaming
  over the runner socket. The page cannot tell which, which is the point.
  """

  use Phoenix.LiveView

  alias Atelier.Stream.Event

  @impl true
  def mount(%{"stream" => stream}, _session, socket) do
    if connected?(socket), do: Atelier.Stream.subscribe(stream)

    {:ok,
     assign(socket,
       page_title: "watch · #{stream}",
       stream: stream,
       text: "",
       lines: [],
       status: "waiting",
       runner: nil
     )}
  end

  @impl true
  def handle_info({:atelier_stream, _stream, %Event{} = event}, socket) do
    socket = assign(socket, runner: event.runner || socket.assigns.runner)

    socket =
      case event do
        %Event{type: :started} ->
          assign(socket, status: "running", text: "", lines: [])

        %Event{type: :delta, data: %{"text" => text}} ->
          assign(socket, text: socket.assigns.text <> text)

        %Event{type: :message, data: %{"text" => text}} ->
          assign(socket, text: text)

        %Event{type: :tool_call, data: %{"name" => name}} ->
          line(socket, "called #{name}")

        %Event{type: :node, node_id: id, data: %{"event" => e}} ->
          line(socket, "node #{id} #{e}")

        %Event{type: :gap, data: %{"dropped" => n}} ->
          line(socket, "#{n} events not shown")

        %Event{type: :done, data: data} ->
          assign(socket, status: data["status"] || "done")

        %Event{type: :error, data: %{"message" => message}} ->
          assign(socket, status: "error: #{message}")

        _ ->
          socket
      end

    {:noreply, socket}
  end

  defp line(socket, text), do: assign(socket, lines: socket.assigns.lines ++ [text])

  @impl true
  def render(assigns) do
    ~H"""
    <main>
      <nav class="meta">
        <a href="/greet">Greeting</a> · <b>Watch</b> · <a href="/atelier">Builder</a>
      </nav>
      <h1>{@stream}</h1>
      <p class="meta">
        {@status}<span :if={@runner}> · from runner <code>{@runner}</code></span>
      </p>
      <p :for={line <- @lines} class="meta">{line}</p>
      <div :if={@text != ""} class="reply text">{@text}</div>
    </main>
    """
  end
end
