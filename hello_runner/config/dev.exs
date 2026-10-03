import Config

if File.exists?(Path.join(__DIR__, "dev_local.exs")), do: import_config("dev_local.exs")
