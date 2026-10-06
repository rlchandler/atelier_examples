defmodule LaunchGraph do
  @moduledoc """
  A host that runs a composition authored as a **graph**.

  The `launch` composition turns a request into a launch brief and an
  announcement through eight agents: a fan-out, a conditional branch, a join,
  a check that repairs in place, a reviewer that sends the run back upstream,
  and an approval gate. The migration that imports it draws the shape.

  `LaunchGraph.Launch` drives it; `LaunchGraph.Host` supplies the checks and
  broadcasts each node event; `LaunchGraphWeb.LaunchLive` is the page.
  """
end
