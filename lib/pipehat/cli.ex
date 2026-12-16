defmodule Pipehat.CLI do
  @moduledoc """
  The command line of pipehat. It parses the arguments, calls the slice of the
  command, and gives back the result.
  """

  alias Pipehat.CLI.Environment
  alias Pipehat.CLI.Result
  alias Pipehat.Features.CompareMessages
  alias Pipehat.Features.CompareMessages.IgnoredFields
  alias Pipehat.Features.ExplainField
  alias Pipehat.Features.GetValue
  alias Pipehat.Shared.Dictionary
  alias Pipehat.Shared.FieldPath
  alias Pipehat.Shared.MessageReader

  @usage """
  Usage:
    pipehat FILE
    pipehat get PATH FILE
    pipehat diff FILE FILE [--ignore PATH]...
    pipehat explain PATH [FILE] [--hl7-version VERSION]

  A path is written as PID-3[2].1, and FILE can be - for the standard input.
  """

  @doc "The entry point of the executable."
  @spec main([String.t()]) :: no_return()
  def main(arguments) do
    result = run(arguments, Environment.system())

    IO.binwrite(:stdio, result.output)
    IO.binwrite(:stderr, result.error)
    System.halt(result.status)
  end

  @doc "Runs a command in an environment, and gives back its result."
  @spec run([String.t()], Environment.t()) :: Result.t()
  def run([help], _environment) when help in ["--help", "-h", "help"] do
    %Result{output: @usage}
  end

  def run(["explain" | arguments], environment) do
    with {:ok, options, positional} <- parse(arguments, hl7_version: :string),
         {:ok, path_text, file} <- path_and_optional_file(positional),
         {:ok, path} <- parse_path(path_text),
         {:ok, selected_dictionary} <- select_dictionary(options, file, environment),
         {:ok, explanation} <- ExplainField.Query.explain(selected_dictionary, path) do
      %Result{output: ExplainField.Renderer.render(explanation)}
    else
      {:error, reason} -> failure(reason)
    end
  end

  def run(["get" | arguments], environment) do
    with {:ok, _options, positional} <- parse(arguments, []),
         {:ok, path_text, file} <- path_and_file(positional),
         {:ok, path} <- parse_path(path_text),
         {:ok, messages} <- read_messages(file, environment) do
      values = Enum.flat_map(messages, &GetValue.Query.values(&1, path))

      %Result{output: Enum.map(values, &[&1, "\n"])}
    else
      {:error, reason} -> failure(reason)
    end
  end

  def run(["diff" | arguments], environment) do
    with {:ok, options, positional} <- parse(arguments, ignore: :keep),
         {:ok, left_file, right_file} <- two_files(positional),
         {:ok, ignored_fields} <- IgnoredFields.parse(Keyword.get_values(options, :ignore)),
         {:ok, left_message} <- read_one_message(left_file, environment),
         {:ok, right_message} <- read_one_message(right_file, environment) do
      differences = CompareMessages.Query.differences(left_message, right_message, ignored_fields)

      %Result{
        status: status(differences),
        output: CompareMessages.Renderer.render(differences)
      }
    else
      {:error, reason} -> failure(reason)
    end
  end

  def run(arguments, environment) do
    with {:ok, _options, positional} <- parse(arguments, []),
         {:ok, file} <- file(positional),
         {:ok, text} <- read_text(file, environment) do
      %Result{output: text}
    else
      {:error, reason} -> failure(reason)
    end
  end

  defp parse(arguments, switches) do
    case OptionParser.parse(arguments, strict: switches) do
      {options, positional, []} -> {:ok, options, positional}
      {_options, _positional, [{option, _value} | _rest]} -> {:error, {:invalid_option, option}}
    end
  end

  defp status([]), do: 0
  defp status(_findings), do: 1

  defp two_files([left_file, right_file]), do: {:ok, left_file, right_file}
  defp two_files(_positional), do: {:error, :usage}

  defp file([file]), do: {:ok, file}
  defp file(_positional), do: {:error, :usage}

  defp path_and_file([path, file]), do: {:ok, path, file}
  defp path_and_file(_positional), do: {:error, :usage}

  defp path_and_optional_file([path]), do: {:ok, path, nil}
  defp path_and_optional_file([path, file]), do: {:ok, path, file}
  defp path_and_optional_file(_positional), do: {:error, :usage}

  defp parse_path(text) do
    with {:error, :invalid_path} <- FieldPath.parse(text), do: {:error, {:invalid_path, text}}
  end

  defp select_dictionary(options, file, environment) do
    case {Keyword.fetch(options, :hl7_version), file} do
      {{:ok, version}, _file} ->
        {:ok, Dictionary.select_version(version)}

      {:error, nil} ->
        {:ok, Dictionary.select_version("2.5.1")}

      {:error, file} ->
        with {:ok, [message | _rest]} <- read_messages(file, environment) do
          {:ok, Dictionary.select(message)}
        end
    end
  end

  defp read_one_message(file, environment) do
    case read_messages(file, environment) do
      {:ok, [message]} -> {:ok, message}
      {:ok, messages} -> {:error, {:several_messages, file, length(messages)}}
      {:error, reason} -> {:error, reason}
    end
  end

  defp read_messages(file, environment) do
    with {:ok, text} <- read_text(file, environment) do
      with {:error, :not_hl7} <- MessageReader.read(text), do: {:error, {:not_hl7, file}}
    end
  end

  defp read_text("-", environment), do: {:ok, environment.read_standard_input.()}

  defp read_text(file, environment) do
    with {:error, posix} <- environment.read_file.(file), do: {:error, {:unreadable, file, posix}}
  end

  defp failure(reason), do: %Result{status: 2, error: ["pipehat: ", describe(reason), "\n"]}

  defp describe(:usage), do: ["the arguments are not complete.\n\n", @usage]
  defp describe({:invalid_option, option}), do: [option, " is not a valid option here."]

  defp describe({:invalid_path, text}) do
    [text, " is not the path of a field. Write a path as PID-3, PID-3.1, or PID-3[2].1."]
  end

  defp describe({:not_a_whole_field, text}) do
    [text, " is not the path of a whole field, such as PID-3."]
  end

  defp describe({:several_messages, file, count}) do
    [file, " holds ", Integer.to_string(count), " messages, and diff takes one from each file."]
  end

  defp describe({:not_defined, path, version}) do
    ["Version ", version, " does not define ", path.path, "."]
  end

  defp describe({:unreadable, file, posix}), do: [file, ": ", :file.format_error(posix)]
  defp describe({:not_hl7, "-"}), do: "the standard input holds no HL7 message."
  defp describe({:not_hl7, file}), do: [file, " holds no HL7 message."]
end
