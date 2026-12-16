defmodule Pipehat.CLI.ViewIssuesRefusedTest do
  # FR-0024 R6
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  describe "viewing issues as JSON" do
    setup do
      result =
        CLI.run(
          ["--check", "--json", Controls.CLI.Environment.file_name()],
          Controls.CLI.Environment.example()
        )

      %{status: result.status, error: IO.iodata_to_binary(result.error)}
    end

    test "is an error", %{status: status} do
      expected_status = 2

      assert status == expected_status
    end

    test "reports the options", %{error: error} do
      expected_error = "pipehat: --json holds no issues, so it cannot be given with --check.\n"

      assert error == expected_error
    end
  end
end
