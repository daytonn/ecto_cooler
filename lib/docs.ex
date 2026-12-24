defmodule EctoCooler.Docs do
  @moduledoc false

  @spec doc(atom(), atom(), String.t()) :: String.t()

  def doc(:all, name, schema) do
    """
    Fetches all #{schema} entries.

    Accepts `:preloads`, `:order_by` and `:where`; other options are passed to the repo.

        #{name}()
        [%#{schema}{id: 1}, %#{schema}{id: 2}]

        #{name}(where: [active: true], order_by: [desc: :id], preloads: [:relation])
    """
  end

  def doc(:change, name, schema) do
    """
    Returns a changeset for an existing #{schema} with the given map or keyword list of changes.

        #{name}(%#{schema}{}, %{attribute: "value"})
        %Ecto.Changeset{}
    """
  end

  def doc(:changeset, name, schema) do
    """
    Returns a blank #{schema} changeset.

        #{name}()
        %Ecto.Changeset{}
    """
  end

  def doc(:create, name, schema) do
    """
    Inserts a #{schema} with the given map or keyword list of attributes.

        #{name}(%{attribute: "value"})
        {:ok, %#{schema}{}}

        #{name}(%{attribute: "invalid"})
        {:error, %Ecto.Changeset{}}
    """
  end

  def doc(:create!, name, schema) do
    """
    Inserts a #{schema} with the given map or keyword list of attributes.
    Raises `Ecto.InvalidChangesetError` if they are invalid.

        #{name}(%{attribute: "value"})
        %#{schema}{}
    """
  end

  def doc(:delete, name, schema) do
    """
    Deletes the given #{schema}. Raises `Ecto.StaleEntryError` if it no longer exists.

        #{name}(%#{schema}{id: 123})
        {:ok, %#{schema}{id: 123}}
    """
  end

  def doc(:delete!, name, schema) do
    """
    Deletes the given #{schema} and returns it without an `:ok` tuple.
    Raises `Ecto.StaleEntryError` if it no longer exists.

        #{name}(%#{schema}{id: 123})
        %#{schema}{id: 123}
    """
  end

  def doc(:get, name, schema) do
    """
    Fetches a single #{schema} by primary key. Returns `nil` if none is found.

    Accepts `:preloads`; other options are passed to the repo.

        #{name}(123)
        %#{schema}{id: 123}

        #{name}(123, preloads: [:relation])
    """
  end

  def doc(:get!, name, schema) do
    """
    Fetches a single #{schema} by primary key. Raises `Ecto.NoResultsError` if none is found.

    Accepts `:preloads`; other options are passed to the repo.

        #{name}(123)
        %#{schema}{id: 123}

        #{name}(123, preloads: [:relation])
    """
  end

  def doc(:get_by, name, schema) do
    """
    Fetches a single #{schema} matching the given map or keyword list. Returns `nil` if none is found.
    Raises `Ecto.MultipleResultsError` if more than one matches.

    Accepts `:preloads`; other options are passed to the repo.

        #{name}(name: "Some Name")
        %#{schema}{name: "Some Name"}

        #{name}(%{name: "Some Name"}, preloads: [:relation])
    """
  end

  def doc(:get_by!, name, schema) do
    """
    Fetches a single #{schema} matching the given map or keyword list.
    Raises `Ecto.NoResultsError` if none is found, or `Ecto.MultipleResultsError` if more than one matches.

    Accepts `:preloads`; other options are passed to the repo.

        #{name}(name: "Some Name")
        %#{schema}{name: "Some Name"}

        #{name}(%{name: "Some Name"}, preloads: [:relation])
    """
  end

  def doc(:update, name, schema) do
    """
    Updates the given #{schema} with a map or keyword list of attributes.
    Raises `Ecto.StaleEntryError` if there are changes to save and it no longer exists.

        #{name}(%#{schema}{id: 123}, %{attribute: "updated"})
        {:ok, %#{schema}{id: 123, attribute: "updated"}}

        #{name}(%#{schema}{id: 123}, %{attribute: "invalid"})
        {:error, %Ecto.Changeset{}}
    """
  end

  def doc(:update!, name, schema) do
    """
    Updates the given #{schema} with a map or keyword list of attributes.
    Raises `Ecto.InvalidChangesetError` if they are invalid, or `Ecto.StaleEntryError` if there are
    changes to save and it no longer exists.

        #{name}(%#{schema}{id: 123}, %{attribute: "updated"})
        %#{schema}{id: 123, attribute: "updated"}
    """
  end
end
