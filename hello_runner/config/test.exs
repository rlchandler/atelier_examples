import Config

# The suite answers as the runner API would (`Req.Test`), so it needs neither
# hello_agent running nor a provider key.
config :atelier_runner,
  store:
    {Atelier.Store.HTTP,
     base_url: "http://localhost:4401/atelier/api/runner",
     key: "test-key",
     retries: 0,
     req_options: [plug: {Req.Test, HelloRunner.FakeHost}]},
  capture: false,
  stream_socket: nil

config :logger, level: :error
