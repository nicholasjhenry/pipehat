defmodule Pipehat.CLI.DiffRefusedFilesTest do
  # FR-0021 R7, R8
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  control_text = Controls.Message.text()

  for {condition, left_text, right_text, expected_error} <- [
        {"first file that holds several messages", control_text <> control_text, control_text,
         "left.hl7 holds 2 messages"},
        {"second file that holds several messages", control_text, control_text <> control_text,
         "right.hl7 holds 2 messages"},
        {"line that belongs to no segment", control_text <> "daily at night\r",
         control_text <> "three times a day\r",
         "left.hl7 holds a line that belongs to no segment"},
        {"segment name in lower case", control_text, control_text <> "nte|1\r",
         "right.hl7 holds a line that belongs to no segment"}
      ] do
    describe "comparing files with #{condition}" do
      setup do
        control_files = %{"left.hl7" => unquote(left_text), "right.hl7" => unquote(right_text)}

        control_environment =
          Controls.CLI.Environment.example(
            read_file: Controls.CLI.Environment.file_reader(control_files)
          )

        result = CLI.run(["diff", "left.hl7", "right.hl7"], control_environment)

        %{status: result.status, error: IO.iodata_to_binary(result.error)}
      end

      test "is a failure to run", %{status: status} do
        expected_status = 2

        assert status == expected_status
      end

      test "reports the file and the reason", %{error: error} do
        assert error =~ unquote(expected_error)
      end
    end
  end

  describe "comparing standard input with itself" do
    setup do
      control_environment = Controls.CLI.Environment.example()

      result = CLI.run(["diff", "-", "-"], control_environment)

      %{error: IO.iodata_to_binary(result.error)}
    end

    test "reports that it can be read once", %{error: error} do
      assert error =~ "the standard input can be one of the two files only"
    end
  end
end
