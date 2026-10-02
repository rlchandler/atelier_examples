defmodule StoryDriver do
  @moduledoc """
  A host that runs a composition through `Atelier.Engine.Driver`.

  The `story` composition is two agents in a chain — an outline, then, once
  somebody approves it, the story. `StoryDriver.Story` implements the driver's
  callbacks against `StoryDriver.Stories`, the host's own record of each
  request, and `Atelier.Engine.Driver.drive/2` does the advancing, the parking
  at the gate and the approving. `StoryDriverWeb.StoryLive` is the page.
  """
end
