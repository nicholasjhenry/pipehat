defmodule Pipehat.CLI.ExplainPathTest do
  # FR-0011 R2, R5, R6
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  for {path, expected_line} <- [
        {"PID-5.2", "PID-5.2  Given Name"},
        {"PID-3[2].1", "PID-3[2].1  ID Number"},
        {"PID-3.4.2", "PID-3.4.2  Universal ID"}
      ] do
    describe "explaining #{path}" do
      setup do
        control_environment = Controls.CLI.Environment.example()

        result = CLI.run(["explain", unquote(path)], control_environment)

        %{output: IO.iodata_to_binary(result.output)}
      end

      test "is the name of the element at the path", %{output: output} do
        line = output |> String.split("\n") |> hd()
        expected_line = unquote(expected_line)

        assert line == expected_line
      end
    end
  end

  for {condition, path, expected_error} <- [
        {"a path in another syntax", "PID.3", "PID.3 is not the path of a field"},
        {"a segment with no field", "PID", "PID is not the path of a field"},
        {"a word", "name", "name is not the path of a field"},
        {"a field the version does not define", "PID-99", "Version 2.5.1 does not define PID-99"},
        {"a component the version does not define", "PID-8.2",
         "Version 2.5.1 does not define PID-8.2"},
        {"a segment the version does not define", "ZPI-1", "Version 2.5.1 does not define ZPI-1"}
      ] do
    describe "explaining #{condition}" do
      setup do
        control_environment = Controls.CLI.Environment.example()

        result = CLI.run(["explain", unquote(path)], control_environment)

        %{status: result.status, error: IO.iodata_to_binary(result.error)}
      end

      test "fails", %{status: status} do
        expected_status = 2

        assert status == expected_status
      end

      test "reports the reason", %{error: error} do
        assert error =~ unquote(expected_error)
      end
    end
  end
end
