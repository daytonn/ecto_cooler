defmodule Mix.Tasks.Ectc.Gen.Schema do
  @shortdoc "Generate a schema module"

  @moduledoc """
  Generate a schema for use in a Phoenix application using EctoCooler

    mix ectc.gen.schema Post posts title:string
  """
  @requirements ["app.config"]

  use Mix.Task

  alias EctoCooler.Templates.Migration
  alias EctoCooler.Templates.Schema

  @impl Mix.Task
  def run(args) do
    Schema.create_schema(args)
    Migration.create_migration(args)
  end
end
