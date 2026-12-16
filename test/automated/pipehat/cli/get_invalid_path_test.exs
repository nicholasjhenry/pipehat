defmodule Pipehat.CLI.GetInvalidPathTest do
  # FR-0009 R6
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  for path <- ["PID", "PID-0", "PID[0]-5", "PID-3[0]", "PID-3.0", "PID-3.1.0"] do
    describe "getting value at #{path}" do
      setup do
        control_environment = Controls.CLI.Environment.example()

        result =
          CLI.run(
            ["get", unquote(path), Controls.CLI.Environment.file_name()],
            control_environment
          )

        %{status: result.status, error: IO.iodata_to_binary(result.error)}
      end

      test "is a failure to run", %{status: status} do
        expected_status = 2

        assert status == expected_status
      end

      test "reports the path", %{error: error} do
        assert error =~ "#{unquote(path)} is not the path of a field"
      end
    end
  end
end
