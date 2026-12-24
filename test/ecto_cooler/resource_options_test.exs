defmodule EctoCooler.ResourceOptionsTest do
  use EctoCooler.RepoCase

  alias EctoCooler.TestSchema.Person

  @read [:all, :get, :get!, :get_by, :get_by!]
  @write [:change, :changeset, :create, :create!, :update, :update!]
  @delete [:delete, :delete!]

  for {name, options, expected} <- [
        {"Read", :read, @read},
        {"Write", :write, @write ++ @delete},
        {"ReadWrite", :read_write, @read ++ @write},
        {"Delete", :delete, @delete},
        {"Only", [only: [:all, :change]], [:all, :change]},
        {"Except", [except: [:change, :changeset]],
         (@read ++ @write ++ @delete) -- [:change, :changeset]},
        {"Suffix", [suffix: true],
         [
           :all_people,
           :change_person,
           :create_person,
           :create_person!,
           :delete_person,
           :delete_person!,
           :get_person,
           :get_person!,
           :get_person_by,
           :get_person_by!,
           :person_changeset,
           :update_person,
           :update_person!
         ]}
      ] do
    context = Module.concat(__MODULE__, name)

    defmodule context do
      use EctoCooler

      using_repo EctoCooler.TestRepo do
        resource(Person, options)
      end
    end

    test "#{inspect(options)} generates exactly the expected functions" do
      generated = Keyword.keys(unquote(context).__info__(:functions)) -- [:__resource__]

      assert generated |> Enum.uniq() |> Enum.sort() == Enum.sort(unquote(expected))
    end
  end

  test "every generated function documents itself by its own name" do
    {:docs_v1, _, _, _, _, _, entries} = Code.fetch_docs(EctoCooler.DocumentedPeople)

    docs = for {{:function, name, _}, _, _, %{"en" => text}, _} <- entries, do: {name, text}

    assert length(docs) == 13
    for {name, text} <- docs, do: assert(text =~ "    #{name}(")
  end

  test "suffixed functions reach the data store" do
    context = Module.concat(__MODULE__, "Suffix")
    {:ok, person} = context.create_person(%{first_name: "Test", last_name: "Person", age: 42})

    assert context.all_people() == [person]
    assert context.get_person_by!(age: 42) == person
  end
end
