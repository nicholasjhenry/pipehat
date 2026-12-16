defmodule Pipehat.CLI.DiffSeveralMessagesTest do
  # FR-0021 R7
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  describe "comparing file that holds several messages" do
    setup do
      control_text = Controls.Message.text() <> Controls.Message.text()
      control_environment = Controls.CLI.Environment.holding(control_text)

      result =
        CLI.run(["diff", Controls.CLI.Environment.file_name(), "-"], control_environment)

      %{status: result.status, error: IO.iodata_to_binary(result.error)}
    end

    test "is a failure to run", %{status: status} do
      expected_status = 2

      assert status == expected_status
    end

    test "reports the file", %{error: error} do
      assert error =~ "some-message.hl7 holds 2 messages"
    end
  end
end
