defmodule Pipehat.CLI.BrowseRefusedTest do
  # FR-0014 R6
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  for {condition, file, attrs, expected_error} <- [
        {"no terminal", "some-message.hl7", [interactive?: false],
         "-i needs a terminal for its input and its output"},
        {"standard input", "-", [],
         "-i needs a file, because the keys come from the standard input"},
        {"browser that fails", "some-message.hl7", [open_browser: {:error, :some_reason}],
         "the browser stopped with an error"}
      ] do
    describe "browsing message with #{condition}" do
      setup do
        attrs =
          Keyword.replace_lazy(unquote(attrs), :open_browser, fn result ->
            fn _browser -> result end
          end)

        control_environment = Controls.CLI.Environment.example(attrs)

        result = CLI.run(["-i", unquote(file)], control_environment)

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
end
