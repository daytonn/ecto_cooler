defmodule EctoCooler.Templates.Schema do
  require EEx

  alias EctoCooler.Env

  EEx.function_from_file(
    :def,
    :generate,
    Path.join(__DIR__, "schema.eex"),
    [:assigns]
  )

  def create_schema([schema_name | [table_name | attributes]]) do
    instance_name = Drops.Inflector.singularize(table_name)
    app_name = Env.get(:app_name, "EctoCooler")

    assigns = %{
      app_name: app_name,
      schema_name: schema_name,
      schema_namespace: Env.get(:schema_namespace, "Schema"),
      binary_id: Env.binary_id?(),
      table_name: table_name,
      instance_name: instance_name,
      fields: fields(attributes),
      attributes: attribute_names(attributes),
      required_attributes:
        attributes |> Enum.reject(&String.ends_with?(&1, ":null")) |> attribute_names()
    }

    content = generate(assigns)

    app_directory = Drops.Inflector.underscore(app_name)
    schema_dir = Env.get(:schema_dir, "lib/#{app_directory}/schema")
    path = Path.expand(schema_dir)
    filepath = "#{path}/#{instance_name}.ex"

    Mix.Generator.create_file(filepath, content)
  end

  def fields(nil), do: []
  def fields([]), do: []
  def fields(attributes), do: Enum.map(attributes, &create_field(&1))

  defp attribute_names(attributes) do
    Enum.map_join(attributes, ", ", fn attribute ->
      ":" <> (attribute |> String.split(":") |> hd())
    end)
  end

  defp create_field(attr) when is_binary(attr) do
    create_field(String.split(attr, ":"))
  end

  defp create_field([field, "references", _] = list) when is_list(list) do
    "field :#{field}, #{reference_type(Env.binary_id?())}"
  end

  defp create_field([field, type, "null"] = list) when is_list(list) do
    "field :#{field}, :#{translate_type(type)}"
  end

  defp create_field([field, type] = list) when is_list(list) do
    "field :#{field}, :#{translate_type(type)}"
  end

  defp reference_type(true), do: ":binary_id"
  defp reference_type(false), do: ":integer"

  defp translate_type("int"), do: "integer"
  defp translate_type("text"), do: "string"
  defp translate_type("bool"), do: "boolean"
  defp translate_type("json"), do: "map"
  defp translate_type(type), do: type
end
