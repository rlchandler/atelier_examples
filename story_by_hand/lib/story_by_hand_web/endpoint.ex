defmodule StoryByHandWeb.Endpoint do
  @moduledoc """
  An ordinary Phoenix endpoint. Nothing here is for Atelier in particular:
  the builder's pages need a LiveView socket, a session, and the static
  bundle, which every LiveView application already has.
  """

  use Phoenix.Endpoint, otp_app: :story_by_hand

  @session_options [
    store: :cookie,
    key: "_story_by_hand_key",
    signing_salt: "story-by-hand",
    same_site: "Lax"
  ]

  socket("/live", Phoenix.LiveView.Socket,
    websocket: [connect_info: [session: @session_options]],
    longpoll: [connect_info: [session: @session_options]]
  )

  plug(Plug.Static, at: "/", from: :story_by_hand, gzip: false, only: ~w(assets))

  plug(Plug.RequestId)
  plug(Plug.Telemetry, event_prefix: [:phoenix, :endpoint])

  plug(Plug.Parsers,
    parsers: [:urlencoded, :multipart, :json],
    pass: ["*/*"],
    json_decoder: Phoenix.json_library()
  )

  plug(Plug.MethodOverride)
  plug(Plug.Head)
  plug(Plug.Session, @session_options)
  plug(StoryByHandWeb.Router)
end
