defmodule Pipehat.CLI.ArgumentsTest do
  # The command line that each command shares
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  for arguments <- [["--help"], ["-h"], ["help"], ["explain", "--help"]] do
    describe "asking for help with #{Enum.join(arguments, " ")}" do
      setup do
        control_environment = Controls.CLI.Environment.example()

        result = CLI.run(unquote(arguments), control_environment)

        %{status: result.status, output: IO.iodata_to_binary(result.output)}
      end

      test "is a success", %{status: status} do
        expected_status = 0

        assert status == expected_status
      end

      test "displays the usage", %{output: output} do
        assert output =~ "Usage:"
      end
    end
  end

  for {condition, arguments, expected_error} <- [
        {"no argument", [], "Usage:"},
        {"too many arguments", ["explain", "PID-3", "a", "b"],
         "the arguments do not fit the command"},
        {"unknown option", ["explain", "PID-3", "--colour"],
         "--colour is not an option of this command"},
        {"option with no value", ["explain", "PID-3", "--hl7-version"],
         "--hl7-version needs a value"},
        {"file and version", ["explain", "PID-3", "some-message.hl7", "--hl7-version", "2.3"],
         "give a file or --hl7-version, and not both"}
      ] do
    describe "running with #{condition}" do
      setup do
        control_environment = Controls.CLI.Environment.example()

        result = CLI.run(unquote(arguments), control_environment)

        %{status: result.status, error: IO.iodata_to_binary(result.error)}
      end

      test "is a failure to run", %{status: status} do
        expected_status = 2

        assert status == expected_status
      end

      test "reports the reason", %{error: error} do
        assert error =~ unquote(expected_error)
      end
    end
  end

  describe "reading message from standard input" do
    setup do
      control_environment =
        Controls.CLI.Environment.example(
          read_standard_input: fn -> Controls.Message.text("2.3") end
        )

      result = CLI.run(["get", "MSH-12", "-"], control_environment)

      %{output: IO.iodata_to_binary(result.output)}
    end

    test "is the value of that message", %{output: output} do
      expected_output = "2.3\n"

      assert output == expected_output
    end
  end

  describe "reading file whose second message is broken" do
    setup do
      control_text = Controls.Message.text() <> "MSH|^~\\&|EPIC\r"
      control_environment = Controls.CLI.Environment.holding(control_text)

      result =
        CLI.run(["get", "MSH-12", Controls.CLI.Environment.file_name()], control_environment)

      %{error: IO.iodata_to_binary(result.error)}
    end

    test "reports the message", %{error: error} do
      assert error =~ "message 2 of some-message.hl7 has no valid MSH segment"
    end
  end
end
