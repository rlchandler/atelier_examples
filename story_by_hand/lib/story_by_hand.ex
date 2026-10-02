defmodule StoryByHand do
  @moduledoc """
  A host that runs a composition with its own loop.

  The `story` composition is two agents in a chain — an outline, then, once
  somebody approves it, the story. `StoryByHand.Story` opens a run, advances
  it to the gate, records the approval, and advances it to the end, calling
  the library at each step. `StoryByHandWeb.StoryLive` is the page that does
  that from a browser.
  """
end
