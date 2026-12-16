defmodule Pipehat.CLI.ViewDescriptionsTest do
  # FR-0005, and the fields of FR-0006
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  for {condition, segment, expected_line} <- [
        {"code of a table", "PID|1|||||||F", "8     Administrative Sex  F  (Female)"},
        {"code with other components", "PV1|1|I^X", "2     Patient Class     I^X  (Inpatient)"},
        {"timestamp", "PID|1||||||19800101", "7     Date/Time of Birth  19800101  (1980-01-01)"},
        {"timestamp with no time", "PID|1||||||^D", "7     Date/Time of Birth  ^D"},
        {"timestamp that is not valid", "PID|1||||||unknown",
         "7     Date/Time of Birth  unknown"},
        {"time in observation", "OBX||TM|||1430", "5     Observation Value  1430  (14:30)"},
        {"time in observation with other components", "OBX||TM^X|||1430",
         "5     Observation Value  1430  (14:30)"},
        {"time of observation type outside the value", "OBX||TM||||||||||||20261215",
         "14    Date/Time of the Observation  20261215  (2026-12-15)"},
        {"number in observation", "OBX||NM|||1430", "5     Observation Value  1430"},
        {"code that the table does not hold", "PID|1|||||||Q", "8     Administrative Sex  Q"},
        {"code of a table with no values", "PID|1||||||||||||||EN", "15     Primary Language  EN"}
      ] do
    describe "viewing #{condition}" do
      setup do
        control_text =
          Controls.Message.segments(["MSH|^~\\&|||||||ACK|||2.5.1", unquote(segment)])

        control_environment = Controls.CLI.Environment.holding(control_text)

        result = CLI.run([Controls.CLI.Environment.file_name()], control_environment)

        line =
          result.output |> IO.iodata_to_binary() |> String.split("\n", trim: true) |> List.last()

        %{words: String.split(line)}
      end

      test "displays the value with its description", %{words: words} do
        expected_words = String.split(unquote(expected_line))

        assert words == expected_words
      end
    end
  end

  describe "viewing time in observation of version 2.7.1" do
    setup do
      control_text =
        Controls.Message.segments(["MSH|^~\\&|||||||ACK|||2.7.1", "OBX||DT|||20261215"])

      control_environment = Controls.CLI.Environment.holding(control_text)

      result = CLI.run([Controls.CLI.Environment.file_name()], control_environment)

      %{output: IO.iodata_to_binary(result.output)}
    end

    test "displays the value with its description", %{output: output} do
      assert output =~ ~r/Observation Value +20261215  \(2026-12-15\)$/m
    end
  end

  describe "viewing name in version that gives the field a table" do
    setup do
      control_text = Controls.Message.segments(["MSH|^~\\&|||||||ACK|||2.7.1", "PID|||||L^JANE"])
      control_environment = Controls.CLI.Environment.holding(control_text)

      result = CLI.run([Controls.CLI.Environment.file_name()], control_environment)

      %{output: IO.iodata_to_binary(result.output)}
    end

    test "displays the name with no description", %{output: output} do
      assert output =~ ~r/Patient Name +L\^JANE$/m
    end
  end

  describe "viewing code in only component" do
    setup do
      control_text = Controls.Message.segments(["MSH|^~\\&|||||||ADT^A01||P|2.5.1"])
      control_environment = Controls.CLI.Environment.holding(control_text)

      result = CLI.run([Controls.CLI.Environment.file_name()], control_environment)

      %{output: IO.iodata_to_binary(result.output)}
    end

    test "displays the description of the component", %{output: output} do
      assert output =~ ~r/Processing ID +P  \(Production\)$/m
    end

    test "displays no description of a value with more components", %{output: output} do
      assert output =~ ~r/Message Type +ADT\^A01$/m
    end
  end
end
