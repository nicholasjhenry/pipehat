defmodule Pipehat.CLI.DiffTest do
  # FR-0021 R1 to R6
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  for {condition, left, right} <- [
        {"equal messages", ["PID|1||12345||DOE^JANE"], ["PID|1||12345||DOE^JANE"]},
        {"trailing empty components", ["PID|1||||DOE^JANE"], ["PID|1||||DOE^JANE^^"]},
        {"absent and empty last field", ["PID|1||||DOE"], ["PID|1||||DOE|||"]},
        {"trailing empty repetition", ["PID|1||12345"], ["PID|1||12345~"]}
      ] do
    describe "comparing #{condition}" do
      setup do
        control_environment =
          Controls.Comparison.environment(unquote(left), unquote(right))

        result =
          CLI.run(
            ["diff", Controls.Comparison.left_file_name(), Controls.Comparison.right_file_name()],
            control_environment
          )

        %{status: result.status, output: IO.iodata_to_binary(result.output)}
      end

      test "is a success", %{status: status} do
        expected_status = 0

        assert status == expected_status
      end

      test "lists no difference", %{output: output} do
        expected_output = ""

        assert output == expected_output
      end
    end
  end

  for {condition, left, right, expected_output} <- [
        {"field that differs", ["PID|1||||DOE^JANE^Q"], ["PID|1||||DOE^JANET^Q"],
         "PID-5\n  - DOE^JANE^Q\n  + DOE^JANET^Q\n"},
        {"several fields that differ", ["PID|1||||DOE||19800101"], ["PID|1||||ROY||19800102"],
         "PID-5\n  - DOE\n  + ROY\nPID-7\n  - 19800101\n  + 19800102\n"},
        {"field in one message only", ["PID|1||||DOE|||F"], ["PID|1||||DOE"], "PID-8\n  - F\n"},
        {"repetition that differs", ["PID|1||123~456"], ["PID|1||123~789"],
         "PID-3[2]\n  - 456\n  + 789\n"},
        {"later segment of same name", ["OBX|1|NM|GLU||5", "OBX|2|NM|NA||7"],
         ["OBX|1|NM|GLU||5", "OBX|2|NM|NA||8"], "OBX[2]-5\n  - 7\n  + 8\n"},
        {"segment in one message only", ["PID|1"], ["PID|1", "NTE|1||FASTING^12H"],
         "NTE\n  + NTE|1||FASTING^12H\n"},
        {"empty field and HL7 null", ["PID|1||||||||DOE"], ["PID|1||||||\"\"||DOE"],
         "PID-7\n  + \"\"\n"}
      ] do
    describe "comparing #{condition}" do
      setup do
        control_environment =
          Controls.Comparison.environment(unquote(left), unquote(right))

        result =
          CLI.run(
            ["diff", Controls.Comparison.left_file_name(), Controls.Comparison.right_file_name()],
            control_environment
          )

        %{status: result.status, output: IO.iodata_to_binary(result.output)}
      end

      test "is a finding", %{status: status} do
        expected_status = 1

        assert status == expected_status
      end

      test "lists the path with each value", %{output: output} do
        expected_output = unquote(expected_output)

        assert output == expected_output
      end
    end
  end
end
