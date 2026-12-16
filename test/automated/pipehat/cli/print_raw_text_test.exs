defmodule Pipehat.CLI.PrintRawTextTest do
  # FR-0007
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  # Line feeds, MLLP framing, and a byte that is not UTF-8, which a reader would change
  @text <<"\vMSH|^~\\&|EPIC\nPID|1||||REN", 0xC9, "\n", 0x1C, "\r">>

  describe "printing raw text of file" do
    setup do
      control_environment = Controls.CLI.Environment.holding(@text, terminal?: false)

      result = CLI.run([Controls.CLI.Environment.file_name()], control_environment)

      %{status: result.status, output: IO.iodata_to_binary(result.output)}
    end

    test "is a success", %{status: status} do
      expected_status = 0

      assert status == expected_status
    end

    test "is the bytes of the file", %{output: output} do
      assert output == @text
    end
  end

  describe "printing raw text with option that is turned off" do
    setup do
      control_environment = Controls.CLI.Environment.holding(@text, terminal?: false)

      result =
        CLI.run(["--no-all", Controls.CLI.Environment.file_name()], control_environment)

      %{output: IO.iodata_to_binary(result.output)}
    end

    test "is the bytes of the file", %{output: output} do
      assert output == @text
    end
  end

  describe "printing raw text of standard input" do
    setup do
      control_environment =
        Controls.CLI.Environment.example(
          terminal?: false,
          read_standard_input: fn -> {:ok, @text} end
        )

      result = CLI.run(["-"], control_environment)

      %{output: IO.iodata_to_binary(result.output)}
    end

    test "is the bytes of the standard input", %{output: output} do
      assert output == @text
    end
  end

  describe "printing raw text of file that does not exist" do
    setup do
      control_environment = Controls.CLI.Environment.example(terminal?: false)

      result = CLI.run([Controls.CLI.Environment.missing_file_name()], control_environment)

      %{status: result.status, error: IO.iodata_to_binary(result.error)}
    end

    test "is a failure to run", %{status: status} do
      expected_status = 2

      assert status == expected_status
    end

    test "reports the file and the reason", %{error: error} do
      assert error =~ "some-missing-message.hl7: no such file or directory"
    end
  end
end
