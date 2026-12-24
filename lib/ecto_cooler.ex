defmodule EctoCooler do
  @moduledoc """
  This module provides a DSL to easily generate the basic functions for a schema.
  This allows the context to focus on interesting, atypical implementations rather
  than the redundant, drifting CRUD functions.
  """

  alias __MODULE__
  alias EctoCooler.Docs
  alias EctoCooler.Helpers
  alias EctoCooler.OptionParser
  alias EctoCooler.ResourceFunctions

  @doc """
  Macro to import `EctoCooler.using_repo/2`

  ## Examples
      use EctoCooler
  """
  defmacro __using__(_) do
    quote do
      import EctoCooler, only: [using_repo: 2]
    end
  end

  @doc """
  Macro to define schema access within a given `Ecto.Repo`

  ## Examples
      using_repo(Repo) do
        resource(Schema)
      end
  """
  defmacro using_repo(repo, do: block) do
    quote do
      Module.register_attribute(__MODULE__, :repo, [])
      Module.put_attribute(__MODULE__, :repo, unquote(repo))
      Module.register_attribute(__MODULE__, :resources, accumulate: true)
      import EctoCooler, only: [resource: 2, resource: 1]
      unquote(block)
      def __resource__(:resources), do: @resources
      Module.delete_attribute(__MODULE__, :resources)
      Module.delete_attribute(__MODULE__, :repo)
    end
  end

  @doc """
  Macro to define CRUD methods for the given `Ecto.Repo` in the using module.

  ## Examples
      ### Generate a complete set of resource functions, suffix defaults to false
      using_repo(Repo) do
        resource(Schema)
      end

      ### Generate a complete set of resource functions, with a _<resource_name> suffix (ie. Posts.get_post_by, Posts.get_post, etc.)
      using_repo(Repo) do
        resource(Schema, suffix: true)
      end

      ### Generate only a given list of functions
      using_repo(Repo) do
        resource(Schema, only: [:get])
      end

      ### Generate every function except those in the given list
      using_repo(Repo) do
        resource(Schema, except: [:delete])
      end

      ### Generate all read operation functions
      using_repo(Repo) do
        resource(Schema, :read)
      end

      ### Generate all data mutation functions (excludes read-only functions)
      using_repo(Repo) do
        resource(Schema, :write)
      end

      ### Generate only delete functions
      using_repo(Repo) do
        resource(Schema, :delete)
      end
  """
  defmacro resource(schema, options \\ [suffix: false]) do
    quote bind_quoted: [schema: schema, options: options] do
      suffix = OptionParser.create_suffix(schema, options)
      schema_name = Helpers.schema_name(schema)
      functions = OptionParser.parse(suffix, options)
      descriptions = Helpers.resource_descriptions(functions)

      Module.put_attribute(__MODULE__, :resources, {@repo, schema, descriptions})

      if all = functions[:all] do
        @doc Docs.doc(:all, all.name, schema_name)
        @spec unquote(all.name)(keyword()) :: list(Ecto.Schema.t())
        def unquote(all.name)(options \\ []),
          do: ResourceFunctions.all(@repo, unquote(schema), options)
      end

      if change = functions[:change] do
        @doc Docs.doc(:change, change.name, schema_name)
        @spec unquote(change.name)(Ecto.Schema.t(), map() | Keyword.t()) :: Ecto.Changeset.t()
        def unquote(change.name)(changeable, changes),
          do: ResourceFunctions.change(unquote(schema), changeable, changes)
      end

      if changeset = functions[:changeset] do
        @doc Docs.doc(:changeset, changeset.name, schema_name)
        @spec unquote(changeset.name)() :: Ecto.Changeset.t()
        def unquote(changeset.name)(), do: ResourceFunctions.changeset(unquote(schema))
      end

      if create = functions[:create] do
        @doc Docs.doc(:create, create.name, schema_name)
        @spec unquote(create.name)(map() | Keyword.t()) ::
                {:ok, Ecto.Schema.t()} | {:error, Ecto.Changeset.t()}
        def unquote(create.name)(attributes),
          do: ResourceFunctions.create(@repo, unquote(schema), attributes)
      end

      if create = functions[:create!] do
        @doc Docs.doc(:create!, create.name, schema_name)
        @spec unquote(create.name)(map() | Keyword.t()) :: Ecto.Schema.t()
        def unquote(create.name)(attributes),
          do: ResourceFunctions.create!(@repo, unquote(schema), attributes)
      end

      if delete = functions[:delete] do
        @doc Docs.doc(:delete, delete.name, schema_name)
        @spec unquote(delete.name)(Ecto.Schema.t()) ::
                {:ok, Ecto.Schema.t()} | {:error, Ecto.Changeset.t()}
        def unquote(delete.name)(struct), do: ResourceFunctions.delete(@repo, struct)
      end

      if delete = functions[:delete!] do
        @doc Docs.doc(:delete!, delete.name, schema_name)
        @spec unquote(delete.name)(Ecto.Schema.t()) :: Ecto.Schema.t()
        def unquote(delete.name)(struct), do: ResourceFunctions.delete!(@repo, struct)
      end

      if get = functions[:get] do
        @doc Docs.doc(:get, get.name, schema_name)
        @spec unquote(get.name)(String.t() | integer(), keyword()) :: Ecto.Schema.t() | nil
        def unquote(get.name)(id, options \\ []),
          do: ResourceFunctions.get(@repo, unquote(schema), id, options)
      end

      if get = functions[:get!] do
        @doc Docs.doc(:get!, get.name, schema_name)
        @spec unquote(get.name)(String.t() | integer(), keyword()) :: Ecto.Schema.t()
        def unquote(get.name)(id, options \\ []),
          do: ResourceFunctions.get!(@repo, unquote(schema), id, options)
      end

      if get_by = functions[:get_by] do
        @doc Docs.doc(:get_by, get_by.name, schema_name)
        @spec unquote(get_by.name)(Keyword.t() | map(), keyword()) :: Ecto.Schema.t() | nil
        def unquote(get_by.name)(attributes, options \\ []),
          do: ResourceFunctions.get_by(@repo, unquote(schema), attributes, options)
      end

      if get_by = functions[:get_by!] do
        @doc Docs.doc(:get_by!, get_by.name, schema_name)
        @spec unquote(get_by.name)(Keyword.t() | map(), keyword()) :: Ecto.Schema.t()
        def unquote(get_by.name)(attributes, options \\ []),
          do: ResourceFunctions.get_by!(@repo, unquote(schema), attributes, options)
      end

      if update = functions[:update] do
        @doc Docs.doc(:update, update.name, schema_name)
        @spec unquote(update.name)(Ecto.Schema.t(), map() | Keyword.t()) ::
                {:ok, Ecto.Schema.t()} | {:error, Ecto.Changeset.t()}
        def unquote(update.name)(struct, attributes),
          do: ResourceFunctions.update(@repo, unquote(schema), struct, attributes)
      end

      if update = functions[:update!] do
        @doc Docs.doc(:update!, update.name, schema_name)
        @spec unquote(update.name)(Ecto.Schema.t(), map() | Keyword.t()) :: Ecto.Schema.t()
        def unquote(update.name)(struct, attributes),
          do: ResourceFunctions.update!(@repo, unquote(schema), struct, attributes)
      end
    end
  end
end
