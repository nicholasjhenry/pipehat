defmodule Pipehat.CLI.ExplainDataTypeTest do
  # FR-0012
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  describe "explaining data type of field" do
    setup do
      control_environment = Controls.CLI.Environment.example()

      result = CLI.run(["explain", "PID-3"], control_environment)

      %{output: IO.iodata_to_binary(result.output)}
    end

    test "displays the code and the name", %{output: output} do
      assert output =~ ~r/^  Data type +CX  Extended Composite ID with Check Digit$/m
    end

    test "is each component in order", %{output: output} do
      components = Regex.scan(~r/^ +(\d+)  .+?  +([A-Z]{2,3})$/m, output, capture: :all_but_first)

      expected_components = [
        ["1", "ST"],
        ["2", "ST"],
        ["3", "ID"],
        ["4", "HD"],
        ["5", "ID"],
        ["6", "HD"],
        ["7", "DT"],
        ["8", "DT"],
        ["9", "CWE"],
        ["10", "CWE"]
      ]

      assert components == expected_components
    end

    test "displays the name of a component", %{output: output} do
      assert output =~ ~r/^ +4  Assigning Authority +HD$/m
    end
  end

  describe "explaining data type of field that has no components" do
    setup do
      control_environment = Controls.CLI.Environment.example()

      result = CLI.run(["explain", "PID-1"], control_environment)

      %{output: IO.iodata_to_binary(result.output)}
    end

    test "displays no list of components", %{output: output} do
      refute output =~ "Components"
    end
  end
end
