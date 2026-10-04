defmodule HelloAgentWeb.WatchLiveTest do
  @moduledoc "The watch page shows a stream as it arrives, from wherever it was run."

  use ExUnit.Case, async: false

  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  alias Atelier.Stream.Event

  @endpoint HelloAgentWeb.Endpoint

  test "shows deltas, tool calls and the end, and which runner sent them" do
    {:ok, view, html} = live(build_conn(), "/watch/greet-ada")
    assert html =~ "waiting"

    say = fn type, data ->
      Atelier.Stream.broadcast(%Event{
        stream: "greet-ada",
        type: type,
        data: data,
        runner: "hello_runner"
      })
    end

    say.(:started, %{})
    say.(:tool_call, %{"name" => "clock"})
    say.(:delta, %{"text" => "Hello "})
    say.(:delta, %{"text" => "Ada"})

    html = render(view)
    assert html =~ "called clock"
    assert html =~ "Hello Ada"
    assert html =~ "hello_runner"

    say.(:done, %{"status" => "completed"})
    assert render(view) =~ "completed"
  end
end
