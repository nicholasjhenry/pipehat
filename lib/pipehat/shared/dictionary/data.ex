defmodule Pipehat.Shared.Dictionary.Data do
  @moduledoc """
  The dictionary data of `priv/dictionary`, compiled into the program.

  `priv/dictionary/SOURCE.md` states where the data comes from and its form.
  """

  @directory Path.expand("../../../../priv/dictionary", __DIR__)
  @versions ~w(2.1 2.2 2.3 2.3.1 2.4 2.5 2.5.1 2.6 2.7 2.7.1)

  compress = fn file ->
    path = Path.join(@directory, file)
    Module.put_attribute(__MODULE__, :external_resource, path)
    path |> File.read!() |> JSON.decode!() |> :erlang.term_to_binary([:compressed])
  end

  Module.register_attribute(__MODULE__, :external_resource, accumulate: true)

  @doc "The versions that have a dictionary, from the lowest to the highest."
  @spec versions() :: [String.t()]
  def versions, do: @versions

  @doc "The definitions of a known version, in the form of its file."
  @spec definitions(String.t()) :: map()
  for version <- @versions do
    def definitions(unquote(version)) do
      :erlang.binary_to_term(unquote(compress.(version <> ".json")))
    end
  end

  @doc "The tables, which every version uses, in the form of their file."
  @spec tables() :: map()
  def tables do
    :erlang.binary_to_term(unquote(compress.("tables.json")))["tables"]
  end
end
