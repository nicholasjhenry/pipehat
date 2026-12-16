defmodule Pipehat.CLI.CheckSeveralMessagesTest do
  # FR-0023 R8, R9
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  describe "checking several messages" do
    setup do
      control_text =
        Controls.Message.segments([
          "MSH|^~\\&|||||20261215||ADT^A01^ADT_A01|MSG00001|P|2.5.1",
          "MSH|^~\\&|||||20261215||ACK|MSG00002|X|2.8",
          "MSH|^~\\&|||||20261215||ACK|MSG00003|X|2.5.1"
        ])

      control_environment = Controls.CLI.Environment.holding(control_text)

      result = CLI.run(["check", Controls.CLI.Environment.file_name()], control_environment)

      %{output: IO.iodata_to_binary(result.output), error: IO.iodata_to_binary(result.error)}
    end

    test "displays each message that has an issue", %{output: output} do
      expected_output =
        "Message 2  ACK  MSG00002\nMSH-11  Processing ID: X is not in table 0103\n" <>
          "Message 3  ACK  MSG00003\nMSH-11  Processing ID: X is not in table 0103\n"

      assert output == expected_output
    end

    test "reports the version that it checked against", %{error: error} do
      expected_error = "pipehat: message 2 declares version 2.8, and is checked as 2.7.1.\n"

      assert error == expected_error
    end
  end
end
