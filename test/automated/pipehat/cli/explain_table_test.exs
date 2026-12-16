defmodule Pipehat.CLI.ExplainTableTest do
  # FR-0013
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  describe "explaining table of field" do
    setup do
      control_environment = Controls.CLI.Environment.example()

      result = CLI.run(["explain", "PID-8"], control_environment)

      %{output: IO.iodata_to_binary(result.output)}
    end

    test "displays the number and the name", %{output: output} do
      assert output =~ ~r/^  Table +0001  Administrative Sex$/m
    end

    test "is each code with its description", %{output: output} do
      [_definition, values] = String.split(output, "  Values\n")

      expected_values =
        "    A  Ambiguous\n    F  Female\n    M  Male\n" <>
          "    N  Not applicable\n    O  Other\n    U  Unknown\n"

      assert values == expected_values
    end
  end

  describe "explaining table of component" do
    setup do
      control_environment = Controls.CLI.Environment.example()

      result = CLI.run(["explain", "PID-3.5"], control_environment)

      %{output: IO.iodata_to_binary(result.output)}
    end

    test "displays the description of a code", %{output: output} do
      assert output =~ ~r/^    MR +Medical record number$/m
    end
  end

  describe "explaining table that has no values" do
    setup do
      control_environment = Controls.CLI.Environment.example()

      result = CLI.run(["explain", "PID-15"], control_environment)

      %{output: IO.iodata_to_binary(result.output)}
    end

    test "displays the number and that it has no values", %{output: output} do
      assert output =~ ~r/^  Table +0296  \(no values in the dictionary\)$/m
    end
  end

  describe "explaining field that has no table" do
    setup do
      control_environment = Controls.CLI.Environment.example()

      result = CLI.run(["explain", "PID-5"], control_environment)

      %{output: IO.iodata_to_binary(result.output)}
    end

    test "displays no table", %{output: output} do
      refute output =~ "Table"
    end
  end
end
