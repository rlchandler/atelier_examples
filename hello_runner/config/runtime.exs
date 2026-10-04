import Config

# In a sandbox: where the host is, and the key it gave this pool of runners.
if url = System.get_env("ATELIER_RUNNER_URL") do
  config :atelier_runner,
    store: {Atelier.Store.HTTP, base_url: url, key: System.fetch_env!("ATELIER_RUNNER_KEY")},
    stream_socket: System.get_env("ATELIER_RUNNER_SOCKET")
end
