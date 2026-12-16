defmodule Pipehat.CLI.ExplainTest do
  # FR-0011 R1
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  describe "explaining field" do
    setup do
      control_environment = Controls.CLI.Environment.example()

      result = CLI.run(["explain", "PID-3"], control_environment)

      %{status: result.status, output: IO.iodata_to_binary(result.output)}
    end

    test "is a success", %{status: status} do
      expected_status = 0

      assert status == expected_status
    end

    test "displays the path and the name", %{output: output} do
      assert output =~ ~r/^PID-3  Patient Identifier List$/m
    end

    test "displays the segment", %{output: output} do
      assert output =~ ~r/^  Segment +PID  Patient Identification$/m
    end

    test "displays that it is required", %{output: output} do
      assert output =~ ~r/^  Required +yes$/m
    end

    test "displays its maximum repetitions", %{output: output} do
      assert output =~ ~r/^  Repetitions +no limit$/m
    end

    test "displays its maximum length", %{output: output} do
      assert output =~ ~r/^  Maximum length +250$/m
    end

    test "displays the version", %{output: output} do
      assert output =~ ~r/^  Version +2\.5\.1$/m
    end
  end
end
