defmodule Pipehat.CLI.DiffInvalidIgnoredFieldTest do
  # FR-0022 R3
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  for path <- ["PID", "PID-5.1", "PID-5[2]", "OBX[2]-5"] do
    describe "comparing messages with ignored field #{path}" do
      setup do
        control_environment = Controls.Comparison.environment(["PID|1"], ["PID|2"])

        result =
          CLI.run(
            [
              "diff",
              Controls.Comparison.left_file_name(),
              Controls.Comparison.right_file_name(),
              "--ignore",
              unquote(path)
            ],
            control_environment
          )

        %{status: result.status, error: IO.iodata_to_binary(result.error)}
      end

      test "is a failure to run", %{status: status} do
        expected_status = 2

        assert status == expected_status
      end

      test "reports the path", %{error: error} do
        assert error =~ "#{unquote(path)} is not the path of a whole field"
      end
    end
  end
end
