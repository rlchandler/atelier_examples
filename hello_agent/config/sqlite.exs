import Config

# What Atelier needs from a SQLite Repo — see atelier's docs/sqlite.md.
#
#   default_transaction_mode: :immediate  required: composition claims rely on
#                                         SQLite's single writer, and Atelier
#                                         refuses to start without it
#   journal_mode: :wal                    readers do not block the writer
#   busy_timeout                          a busy writer is waited for, not failed
#   auto_vacuum (as a custom pragma)      pruned traces free disk space; it must
#                                         be set before the first table exists,
#                                         and exqlite's own option comes too late
config :hello_agent, HelloAgent.Repo,
  database:
    Path.expand(
      "../priv/hello_agent_#{config_env()}#{System.get_env("MIX_TEST_PARTITION")}.db",
      __DIR__
    ),
  journal_mode: :wal,
  busy_timeout: 5_000,
  default_transaction_mode: :immediate,
  custom_pragmas: [auto_vacuum: "INCREMENTAL"],
  # Postgres-only settings from the environment's own file, unset here.
  hostname: nil,
  username: nil,
  password: nil
