defmodule Pipehat.Controls.CLI.Environment do
  @moduledoc """
  The canonical environment: a terminal, and one file that holds the canonical
  message.
  """

  alias Pipehat.CLI
  alias Pipehat.Controls

  def file_name, do: "some-message.hl7"
  def missing_file_name, do: "some-missing-message.hl7"

  def example(attrs \\ %{}) do
    defaults = %{
      terminal?: true,
      interactive?: true,
      open_browser: fn _browser -> :ok end,
      read_file: file_reader(%{file_name() => Controls.Message.text()}),
      read_standard_input: fn -> {:ok, Controls.Message.text()} end,
      masking_key: Controls.MaskingKey.example()
    }

    struct!(CLI.Environment, Enum.into(attrs, defaults))
  end

  @doc "An environment whose one file holds the given text."
  def holding(text, attrs \\ %{}) do
    attrs |> Enum.into(%{read_file: file_reader(%{file_name() => text})}) |> example()
  end

  def file_reader(files) do
    fn path ->
      case files do
        %{^path => text} -> {:ok, text}
        _other -> {:error, :enoent}
      end
    end
  end
end
