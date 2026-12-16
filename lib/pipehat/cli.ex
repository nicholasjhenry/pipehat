defmodule Pipehat.CLI do
  @moduledoc """
  The command line of pipehat. It parses the arguments, calls the slice of the
  command, and gives back the result.
  """

  alias Pipehat.CLI.Environment
  alias Pipehat.CLI.Result
  alias Pipehat.CLI.StandardOutput
  alias Pipehat.Features.BrowseMessage.Browser
  alias Pipehat.Features.CheckMessage
  alias Pipehat.Features.CompareMessages
  alias Pipehat.Features.CompareMessages.IgnoredFields
  alias Pipehat.Features.ExplainField
  alias Pipehat.Features.GetValue
  alias Pipehat.Features.MaskMessage
  alias Pipehat.Features.PrintJSON
  alias Pipehat.Features.ViewMessage
  alias Pipehat.Shared.Dictionary
  alias Pipehat.Shared.FieldPath
  alias Pipehat.Shared.LabelledView
  alias Pipehat.Shared.MessageReader

  @usage """
  Usage:
    pipehat [--all] [--check | --json] [--mask] FILE
    pipehat -i [--all] [--check] [--mask] FILE
    pipehat get PATH FILE
    pipehat diff FILE FILE [--ignore PATH]...
    pipehat check FILE
    pipehat explain PATH [FILE | --hl7-version VERSION]

  A path is written as PID-3[2].1, and FILE can be - for the standard input.
  -i opens the first message in a browser, where each key is shown.
  check looks at the required fields, the codes, and the lengths of fields only.
  --all displays the empty fields too.
  --check displays under each field what check would list for it.
  --json prints one JSON object for each message.
  --mask replaces the names, identifiers, dates, addresses, and phone numbers of the
  patient, next of kin, guarantor, and insured person. It takes its key from the
  variable PIPEHAT_MASK_KEY, which needs 16 characters or more.
  """

  @view_switches [
    all: :boolean,
    check: :boolean,
    interactive: :boolean,
    json: :boolean,
    mask: :boolean
  ]

  @minimum_masking_key_length 16

  @mask_notice "Only PID, NK1, GT1, and IN1 are masked. Other text, such as NTE-3, OBX-5, " <>
                 "PV1-19, MRG, and the group number in IN1-8, can still identify a person."

  @doc "The entry point of the executable."
  @spec main([String.t()]) :: no_return()
  def main(arguments) do
    # The logger would report a closed pipe, which is no fault of a command
    :logger.set_primary_config(:level, :none)

    # Bytes then pass unchanged through each device, whatever their encoding is
    :io.setopts(:standard_io, encoding: :latin1)
    :io.setopts(:standard_error, encoding: :latin1)

    result = run(arguments, Environment.system())

    write_error(result.error)
    System.halt(write_output(result))
  end

  defp write_output(result) do
    case StandardOutput.write(result.output) do
      :ok ->
        result.status

      {:error, reason} ->
        write_error(notice(["the output cannot be written: ", :file.format_error(reason), "."]))
        2
    end
  end

  defp write_error(text) do
    IO.binwrite(:stderr, text)
  rescue
    # There is no place left to report that the standard error is closed
    ErlangError -> :ok
  end

  @doc "Runs a command in an environment, and gives back its result."
  @spec run([String.t()], Environment.t()) :: Result.t()
  def run(arguments, environment) do
    # What follows `--` names files, also where it looks like an option
    options = Enum.take_while(arguments, &(&1 != "--"))

    if options == ["help"] or "--help" in options or "-h" in options do
      %Result{output: @usage}
    else
      run_command(arguments, environment)
    end
  end

  defp run_command(["explain" | arguments], environment) do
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

  defp run_command(["get" | arguments], environment) do
    with {:ok, _options, positional} <- parse(arguments, []),
         {:ok, path_text, file} <- path_and_file(positional),
         {:ok, path} <- parse_path(path_text),
         {:ok, messages, source} <- read_messages(file, environment) do
      values = Enum.flat_map(messages, &GetValue.Query.values(&1, path))

      %Result{output: Enum.map(values, &[&1, "\n"]), error: source.notice}
    else
      {:error, reason} -> failure(reason)
    end
  end

  defp run_command(["diff" | arguments], environment) do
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

  defp run_command(["check" | arguments], environment) do
    with {:ok, _options, positional} <- parse(arguments, []),
         {:ok, file} <- file(positional),
         {:ok, messages, source} <- read_messages(file, environment) do
      checks = CheckMessage.Query.check(messages)

      %Result{
        status: checks |> Enum.flat_map(& &1.issues) |> status(),
        output: CheckMessage.Renderer.render(checks),
        error: [source.notice, check_notice(checks)]
      }
    else
      {:error, reason} -> failure(reason)
    end
  end

  defp run_command(arguments, environment) do
    with {:ok, options, positional} <-
           parse(arguments, @view_switches),
         {:ok, file} <- file(positional),
         :ok <- check_options(options),
         {:ok, mask} <- mask(options, environment) do
      cond do
        options[:interactive] ->
          browse(file, mask, options, environment)

        environment.terminal? or Enum.any?(Keyword.values(options)) ->
          print_messages(file, mask, options, environment)

        true ->
          print_raw_text(file, environment)
      end
    else
      {:error, reason} -> failure(reason)
    end
  end

  defp browse("-", _mask, _options, _environment), do: failure(:browser_needs_file)

  defp browse(_file, _mask, _options, %Environment{interactive?: false}),
    do: failure(:browser_needs_terminal)

  defp browse(file, {mask, mask_notice}, options, environment) do
    with {:ok, [message | _rest] = messages, source} <- read_messages(file, environment),
         all_fields? = Keyword.get(options, :all, false),
         {[view], check_notice} = views([mask.(message)], options),
         browser = Browser.open(view, length(messages), all_fields?),
         :ok <- open(browser, environment) do
      %Result{error: [source.notice, check_notice, mask_notice]}
    else
      {:error, reason} -> failure(reason)
    end
  end

  defp open(browser, environment) do
    with {:error, reason} <- environment.open_browser.(browser),
         do: {:error, {:browser_failed, reason}}
  end

  # The bytes pass through unread, so that pipehat is safe in the middle of a script
  defp print_raw_text(file, environment) do
    case read_text(file, environment) do
      {:ok, text} -> %Result{output: text}
      {:error, reason} -> failure(reason)
    end
  end

  defp print_messages(file, {mask, mask_notice}, options, environment) do
    case read_messages(file, environment) do
      {:ok, messages, source} ->
        {output, check_notice} =
          messages |> Enum.map(mask) |> write_messages(source, options, environment)

        %Result{output: output, error: [source.notice, check_notice, mask_notice]}

      {:error, reason} ->
        failure(reason)
    end
  end

  defp write_messages(messages, source, options, environment) do
    all_fields? = Keyword.get(options, :all, false)

    cond do
      options[:json] ->
        {views, check_notice} = views(messages, options)

        {Enum.map(views, &PrintJSON.Renderer.render(&1, all_fields?)), check_notice}

      environment.terminal? or all_fields? or options[:check] ->
        {views, check_notice} = views(messages, options)
        texts = Enum.map(views, &ViewMessage.Renderer.render(&1, all_fields?))

        {Enum.intersperse(texts, "\n"), check_notice}

      true ->
        # The text keeps the encoding that its MSH-18 can name
        text =
          messages
          |> Enum.map(&to_string/1)
          |> :unicode.characters_to_binary(:utf8, source.encoding)

        {text, ""}
    end
  end

  # The labelled view of each message, and what a check of them reports
  defp views(messages, options) do
    if options[:check] do
      checks = CheckMessage.Query.check(messages)

      {Enum.map(checks, & &1.view), check_notice(checks)}
    else
      {Enum.map(messages, &LabelledView.build(&1, Dictionary.select(&1))), ""}
    end
  end

  defp check_notice(checks) do
    checks |> CheckMessage.Renderer.render_versions() |> Enum.map(&notice/1)
  end

  defp check_options(options) do
    cond do
      options[:interactive] && options[:json] -> {:error, :browser_as_json}
      options[:check] && options[:json] -> {:error, :issues_as_json}
      true -> :ok
    end
  end

  # What --mask does to a message, and what it reports
  defp mask(options, environment) do
    if options[:mask] do
      with {:ok, masking_key} <- masking_key(environment) do
        {:ok, {&MaskMessage.Query.mask(&1, masking_key), notice(@mask_notice)}}
      end
    else
      {:ok, {&Function.identity/1, ""}}
    end
  end

  # A shorter key can be found by trying each one
  defp masking_key(%Environment{masking_key: masking_key}) when is_binary(masking_key) do
    if String.length(masking_key) >= @minimum_masking_key_length,
      do: {:ok, masking_key},
      else: {:error, :no_masking_key}
  end

  defp masking_key(_environment), do: {:error, :no_masking_key}

  defp parse(arguments, switches) do
    case OptionParser.parse(arguments, strict: switches, aliases: aliases(switches)) do
      {options, positional, []} -> {:ok, options, positional}
      {_options, _positional, [{option, _value} | _rest]} -> {:error, invalid(option, switches)}
    end
  end

  defp aliases(switches), do: if(switches[:interactive], do: [i: :interactive], else: [])

  defp invalid(option, switches) do
    known_options = for {name, _type} <- switches, do: OptionParser.to_argv([{name, "x"}]) |> hd()

    if option in known_options, do: {:no_value, option}, else: {:unknown_option, option}
  end

  defp status([]), do: 0
  defp status(_findings), do: 1

  defp two_files(["-", "-"]), do: {:error, :standard_input_twice}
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
      {{:ok, version}, nil} ->
        {:ok, Dictionary.select_version(version)}

      {{:ok, _version}, _file} ->
        {:error, :file_and_version}

      {:error, nil} ->
        {:ok, Dictionary.select_version("2.5.1")}

      {:error, file} ->
        with {:ok, [message | _rest], _source} <- read_messages(file, environment) do
          {:ok, Dictionary.select(message)}
        end
    end
  end

  defp read_one_message(file, environment) do
    case read_messages(file, environment) do
      {:ok, [message], %{left_out_lines: 0}} -> {:ok, message}
      {:ok, [_message], _source} -> {:error, {:left_out_line, file}}
      {:ok, messages, _source} -> {:error, {:several_messages, file, length(messages)}}
      {:error, reason} -> {:error, reason}
    end
  end

  defp read_messages(file, environment) do
    with {:ok, text} <- read_text(file, environment) do
      case MessageReader.read(text) do
        {:ok, messages, source} ->
          {:ok, messages, Map.put(source, :notice, left_out_notice(file, source.left_out_lines))}

        {:error, :not_hl7} ->
          {:error, {:not_hl7, file}}

        {:error, {:invalid_message, number}} ->
          {:error, {:invalid_message, file, number}}
      end
    end
  end

  defp left_out_notice(_file, 0), do: ""

  defp left_out_notice(file, 1) do
    notice([name(file), ": 1 line that belongs to no message is left out."])
  end

  defp left_out_notice(file, count) do
    count = Integer.to_string(count)

    notice([name(file), ": ", count, " lines that belong to no message are left out."])
  end

  defp read_text("-", environment) do
    with {:error, _reason} <- environment.read_standard_input.(),
         do: {:error, :unreadable_standard_input}
  end

  defp read_text(file, environment) do
    with {:error, posix} <- environment.read_file.(file), do: {:error, {:unreadable, file, posix}}
  end

  defp failure(reason), do: %Result{status: 2, error: notice(describe(reason))}

  defp notice(text), do: ["pipehat: ", text, "\n"]

  defp describe(:usage), do: ["the arguments do not fit the command.\n\n", @usage]
  defp describe({:unknown_option, option}), do: [option, " is not an option of this command."]
  defp describe({:no_value, option}), do: [option, " needs a value."]

  defp describe(:no_masking_key) do
    "--mask needs a key of 16 characters or more in the variable PIPEHAT_MASK_KEY."
  end

  defp describe(:browser_as_json) do
    "-i displays a browser, so it cannot be given with --json."
  end

  defp describe(:issues_as_json) do
    "--json holds no issues, so it cannot be given with --check."
  end

  defp describe(:browser_needs_file) do
    "-i needs a file, because the keys come from the standard input."
  end

  defp describe(:browser_needs_terminal) do
    "-i needs a terminal for its input and its output."
  end

  defp describe({:browser_failed, reason}) do
    ["the browser stopped with an error: ", inspect(reason), "."]
  end

  defp describe(:standard_input_twice) do
    "the standard input can be one of the two files only."
  end

  defp describe({:left_out_line, file}) do
    [name(file), " holds a line that belongs to no message, so it cannot be compared."]
  end

  defp describe(:file_and_version), do: "give a file or --hl7-version, and not both."

  defp describe({:invalid_path, text}) do
    [visible(text), " is not the path of a field. Write a path as PID-3, PID-3.1, or PID-3[2].1."]
  end

  defp describe({:not_a_whole_field, text}) do
    [visible(text), " is not the path of a whole field, such as PID-3."]
  end

  defp describe({:several_messages, file, count}) do
    [
      name(file),
      " holds ",
      Integer.to_string(count),
      " messages, and diff takes one from each file."
    ]
  end

  defp describe({:not_defined, path, version}) do
    ["Version ", version, " does not define ", path.path, "."]
  end

  defp describe(:unreadable_standard_input), do: "the standard input cannot be read."

  defp describe({:unreadable, file, posix}), do: [file, ": ", :file.format_error(posix)]
  defp describe({:not_hl7, file}), do: [name(file), " holds no HL7 message."]

  defp describe({:invalid_message, file, number}) do
    number = Integer.to_string(number)

    ["message ", number, " of ", name(file), " has no valid MSH segment, with a type in MSH-9."]
  end

  defp visible(""), do: "An empty text"
  defp visible(text), do: text

  defp name("-"), do: "the standard input"
  defp name(file), do: file
end
