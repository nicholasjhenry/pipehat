defmodule Pipehat.CLI.GetTest do
  # FR-0009
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  for {condition, path, expected_output} <- [
        {"component", "PID-5.2", "JANE\n"},
        {"whole field", "PID-5", "DOE^JANE^Q\n"},
        {"first repetition by default", "PID-3.1", "12345\n"},
        {"named repetition", "PID-3[2].1", "99887\n"},
        {"each repetition", "PID-3[*].1", "12345\n99887\n"},
        {"component with subcomponents", "PID-3[2].4", "CITY&2.16&ISO\n"},
        {"segment by its number", "OBX[2]-5", "7\n"},
        {"first segment by default", "OBX-5", "5\n"},
        {"each segment", "OBX[*]-5", "5\n7\n\n"},
        {"each repetition of each segment", "OBX[*]-5[*]", "5\n6\n7\n\n"},
        {"field with no value", "PID-2", "\n"},
        {"segment that is absent", "NK1-2", "\n"}
      ] do
    describe "getting value of #{condition}" do
      setup do
        control_text =
          Controls.Message.segments([
            "MSH|^~\\&|EPIC||||||ADT^A01",
            "PID|1||12345^^^HOSP^MR~99887^^^CITY&2.16&ISO^PI||DOE^JANE^Q",
            "OBX|1||||5~6",
            "OBX|2||||7",
            "OBX|3"
          ])

        control_environment = Controls.CLI.Environment.holding(control_text)

        result =
          CLI.run(
            ["get", unquote(path), Controls.CLI.Environment.file_name()],
            control_environment
          )

        %{status: result.status, output: IO.iodata_to_binary(result.output)}
      end

      test "is a success", %{status: status} do
        expected_status = 0

        assert status == expected_status
      end

      test "is the value on its own line", %{output: output} do
        expected_output = unquote(expected_output)

        assert output == expected_output
      end
    end
  end

  describe "getting value from message that declares other delimiters" do
    setup do
      control_text =
        Controls.Message.segments(["MSH|$*!%|EPIC||||||ADT$A01", "PID|1||7$$$A%B!T!C*8"])

      control_environment = Controls.CLI.Environment.holding(control_text)

      result =
        CLI.run(["get", "PID-3", Controls.CLI.Environment.file_name()], control_environment)

      %{output: IO.iodata_to_binary(result.output)}
    end

    test "joins the components as the message does", %{output: output} do
      expected_output = "7$$$A%B!T!C\n"

      assert output == expected_output
    end
  end

  describe "getting value from several messages" do
    setup do
      control_text = Controls.Message.text("2.3") <> Controls.Message.text("2.5")
      control_environment = Controls.CLI.Environment.holding(control_text)

      result =
        CLI.run(["get", "MSH-12", Controls.CLI.Environment.file_name()], control_environment)

      %{output: IO.iodata_to_binary(result.output)}
    end

    test "is one line for each message", %{output: output} do
      expected_output = "2.3\n2.5\n"

      assert output == expected_output
    end
  end
end
