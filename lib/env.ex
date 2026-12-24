defmodule EctoCooler.Env do
  def get(key), do: safe_get(Application.fetch_env(:ecto_cooler, key))
  def get(key, default), do: safe_get(Application.fetch_env(:ecto_cooler, key), default)

  # Falls back to the Phoenix app's own `generators` config, found through `app_slug`.
  def binary_id?, do: binary_id?(:ecto_cooler) or binary_id?(get(:app_slug))

  defp binary_id?(app) do
    app |> Application.get_env(:generators, []) |> Keyword.get(:binary_id, false)
  end

  defp safe_get(:error, default), do: default
  defp safe_get({:ok, value}, _), do: value
  defp safe_get(:error), do: nil
  defp safe_get({:ok, value}), do: value
end
