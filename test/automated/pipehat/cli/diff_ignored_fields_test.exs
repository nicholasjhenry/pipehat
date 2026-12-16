defmodule Pipehat.CLI.DiffIgnoredFieldsTest do
  # FR-0022. The canonical pair differs in MSH-7 and MSH-10.
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  @left ["PID|1||||DOE||19800101", "OBX|1||||5", "OBX|2||||6"]
  @right ["PID|1||||ROY||19800102", "OBX|1||||7", "OBX|2||||8"]

  for {condition, options, expected_paths} <- [
        {"default ignored fields", [], ~w(PID-5 PID-7 OBX-5 OBX[2]-5)},
        {"one more ignored field", ~w[--ignore PID-7], ~w(PID-5 OBX-5 OBX[2]-5)},
        {"several more ignored fields", ~w[--ignore PID-7 --ignore OBX-5], ~w[PID-5]}
      ] do
    describe "comparing messages with #{condition}" do
      setup do
        control_environment = Controls.Comparison.environment(@left, @right)

        result =
          CLI.run(
            ["diff", Controls.Comparison.left_file_name(), Controls.Comparison.right_file_name()] ++
              unquote(options),
            control_environment
          )

        paths =
          result.output
          |> IO.iodata_to_binary()
          |> String.split("\n")
          |> Enum.filter(&(&1 =~ ~r/^\w/))

        %{paths: paths}
      end

      test "lists the other fields that differ", %{paths: paths} do
        expected_paths = unquote(expected_paths)

        assert paths == expected_paths
      end
    end
  end
end
