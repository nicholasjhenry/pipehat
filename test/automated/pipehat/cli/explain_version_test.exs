defmodule Pipehat.CLI.ExplainVersionTest do
  # FR-0011 R3, R4
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  for {condition, arguments, expected_version} <- [
        {"a named version", ["--hl7-version", "2.3"], "2.3"},
        {"a version with no dictionary", ["--hl7-version", "2.8"],
         "2.7.1 (the nearest to 2.8, which has no dictionary)"},
        {"a version that is a word", ["--hl7-version", "latest"],
         "2.5.1 (the default, because no version number is declared)"},
        {"a file of version 2.4", [Controls.CLI.Environment.file_name()], "2.4"}
      ] do
    describe "explaining field with #{condition}" do
      setup do
        control_text = Controls.Message.text("2.4")
        control_environment = Controls.CLI.Environment.holding(control_text)

        result = CLI.run(["explain", "PID-7" | unquote(arguments)], control_environment)

        [version] =
          Regex.run(~r/^  Version +(.*)$/m, IO.iodata_to_binary(result.output),
            capture: :all_but_first
          )

        %{version: version}
      end

      test "is explained with that version", %{version: version} do
        expected_version = unquote(expected_version)

        assert version == expected_version
      end
    end
  end

  for {condition, text, file_name, expected_error} <- [
        {"a file that does not exist", "", Controls.CLI.Environment.missing_file_name(),
         "some-missing-message.hl7: no such file or directory"},
        {"a file that holds no message", "some text", Controls.CLI.Environment.file_name(),
         "some-message.hl7 holds no HL7 message"}
      ] do
    describe "explaining field with #{condition}" do
      setup do
        control_environment = Controls.CLI.Environment.holding(unquote(text))

        result = CLI.run(["explain", "PID-7", unquote(file_name)], control_environment)

        %{status: result.status, error: IO.iodata_to_binary(result.error)}
      end

      test "fails", %{status: status} do
        expected_status = 2

        assert status == expected_status
      end

      test "reports the reason", %{error: error} do
        assert error =~ unquote(expected_error)
      end
    end
  end
end
