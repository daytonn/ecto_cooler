defmodule EctoCooler.GeneratorsTest do
  # Changes application env and the Mix shell, so it cannot run async.
  use ExUnit.Case

  alias Mix.Tasks.Ectc.Gen

  @moduletag :tmp_dir

  setup %{tmp_dir: tmp_dir} do
    previous = Application.get_all_env(:ecto_cooler)
    shell = Mix.shell()
    Mix.shell(Mix.Shell.Process)

    Application.put_all_env(
      ecto_cooler: [
        app_name: "GenApp",
        app_slug: :gen_app,
        repo_dir: Path.join(tmp_dir, "repo"),
        schema_dir: Path.join(tmp_dir, "schema"),
        migration_dir: Path.join(tmp_dir, "migrations")
      ]
    )

    on_exit(fn ->
      Mix.shell(shell)
      Application.delete_env(:gen_app, :generators)

      for {key, _} <- Application.get_all_env(:ecto_cooler),
          do: Application.delete_env(:ecto_cooler, key)

      Application.put_all_env(ecto_cooler: previous)
    end)
  end

  test "generated schema compiles and casts every field", %{tmp_dir: tmp_dir} do
    Gen.Schema.run(
      ~w(Post posts title:string body:text bio:string:null views:int live:bool meta:json user_id:references:users)
    )

    [{schema, _}] = Code.compile_file(Path.join(tmp_dir, "schema/post.ex"))
    [{_migration, _}] = Code.compile_file(migration(tmp_dir))

    attrs = %{title: "t", body: "b", bio: "x", views: 1, live: true, meta: %{a: 1}, user_id: 7}
    assert %{valid?: true, changes: ^attrs} = schema.changeset(struct(schema), attrs)

    errors = schema.changeset(struct(schema), %{}).errors
    assert Enum.sort(Keyword.keys(errors)) == [:body, :live, :meta, :title, :user_id, :views]
  end

  test "schema and migration both use the Phoenix binary_id setting", %{tmp_dir: tmp_dir} do
    Application.put_env(:gen_app, :generators, timestamp_type: :utc_datetime, binary_id: true)
    Gen.Schema.run(~w(Item items user_id:references:users))

    schema = File.read!(Path.join(tmp_dir, "schema/item.ex"))
    assert schema =~ "@primary_key {:id, :binary_id, autogenerate: true}"
    assert schema =~ "field :user_id, :binary_id"

    migration = File.read!(migration(tmp_dir))
    assert migration =~ "add :id, :binary_id, primary_key: true"
    assert migration =~ "references(:users, type: :binary_id)"
  end

  test "gen.repo uses the given schema name", %{tmp_dir: tmp_dir} do
    Gen.Repo.run(~w(Accounts User users name:string))

    context = File.read!(Path.join(tmp_dir, "repo/accounts.ex"))
    assert context =~ "alias GenApp.Schema.User"
    assert context =~ "resource(User)"
    assert File.exists?(Path.join(tmp_dir, "schema/user.ex"))
  end

  test "gen.repo with missing arguments prints help" do
    Gen.Repo.run(~w(Accounts User))
    assert_received {:mix_shell, :error, [message]}
    assert message =~ "mix ectc.gen.repo"
  end

  test "an existing file is kept when overwriting is declined", %{tmp_dir: tmp_dir} do
    path = Path.join(tmp_dir, "schema/post.ex")
    File.mkdir_p!(Path.dirname(path))
    File.write!(path, "# custom code")

    send(self(), {:mix_shell_input, :yes?, false})
    Gen.Schema.run(~w(Post posts title:string))

    assert File.read!(path) == "# custom code"
  end

  defp migration(tmp_dir) do
    [path] = Path.wildcard(Path.join(tmp_dir, "migrations/*.exs"))
    path
  end
end
