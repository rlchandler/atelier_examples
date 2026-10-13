import Config

# What Atelier needs from a SQLite Repo — see atelier's docs/sqlite.md.
#
#   default_transaction_mode: :immediate  required: composition claims rely on
#                                         SQLite's single writer, and Atelier
#                                         refuses to start without it
#   journal_mode: :wal                    readers do not block the writer
#   busy_timeout                          a busy writer is waited for, not failed
#   after_connect                         pruned traces free disk space: a new
#                                         database gets auto_vacuum, and nothing
#                                         is written on any other (custom_pragmas
#                                         writes on every connection)
config :hello_agent, HelloAgent.Repo,
  database:
    Path.expand(
      "../priv/hello_agent_#{config_env()}#{System.get_env("MIX_TEST_PARTITION")}.db",
      __DIR__
    ),
  journal_mode: :wal,
  busy_timeout: 5_000,
  default_transaction_mode: :immediate,
  after_connect: {Atelier, :sqlite_after_connect, []},
  # Postgres-only settings from the environment's own file, unset here.
  hostname: nil,
  username: nil,
  password: nil
