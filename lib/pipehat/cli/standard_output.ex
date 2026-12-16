defmodule Pipehat.CLI.StandardOutput do
  @moduledoc """
  Writes bytes to the standard output, and states why a write failed.

  It opens the file of the standard output, because the device of the Erlang system
  hides the reason of a failure. A full disk then looks the same as a closed pipe.
  """

  @spec write(iodata()) :: :ok | {:error, File.posix() | :terminated}
  def write(output) do
    case :file.open(~c"/dev/stdout", [:raw, :write, :append]) do
      {:ok, file} -> write_to_file(file, output)
      {:error, _reason} -> write_to_device(output)
    end
  end

  defp write_to_file(file, output) do
    case :file.write(file, output) do
      # The reader of a pipe can close it before the output ends, as `head` does
      {:error, :epipe} -> :ok
      result -> result
    end
  end

  defp write_to_device(output) do
    IO.binwrite(:stdio, output)
  rescue
    ErlangError -> {:error, :terminated}
  end
end
