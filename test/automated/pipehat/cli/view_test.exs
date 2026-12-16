defmodule Pipehat.CLI.ViewTest do
  # FR-0001
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  describe "viewing message on terminal" do
    setup do
      control_text =
        Controls.Message.segments([
          "MSH|^~\\&|EPIC||||20261215143000||ADT^A01|MSG00001|P|2.5.1",
          "PID|1||12345^^^HOSP^MR~99887^^^CITY^PI||DOE^JANE^Q",
          "ZPI|some value",
          "OBX|1|NM|GLU||5",
          "OBX|2|NM|NA||7\e[2J"
        ])

      control_environment = Controls.CLI.Environment.holding(control_text)

      result = CLI.run([Controls.CLI.Environment.file_name()], control_environment)

      %{status: result.status, output: IO.iodata_to_binary(result.output)}
    end

    test "is a success", %{status: status} do
      expected_status = 0

      assert status == expected_status
    end

    test "displays the name of each segment", %{output: output} do
      assert output =~ ~r/^PID  Patient Identification$/m
    end

    test "displays the position, the name, and the value of a field", %{output: output} do
      assert output =~ ~r/^ +5     Patient Name +DOE\^JANE\^Q$/m
    end

    test "displays the number of a repetition", %{output: output} do
      assert output =~ ~r/^ +3\[2\]  Patient Identifier List +99887\^\^\^CITY\^PI$/m
    end

    test "displays the number of a later segment", %{output: output} do
      assert output =~ ~r/^OBX\[2\]  Observation\/Result$/m
    end

    test "displays an unknown segment with no name", %{output: output} do
      assert output =~ ~r/^ZPI\n +1 +some value$/m
    end

    test "displays no control character", %{output: output} do
      assert output =~ "7�[2J"
    end
  end

  for {condition, segments} <- [
        {"header", ["MSH|^~\\&|A\eB||||||ACK"]},
        {"value with a description", ["MSH|^~\\&|||||||ACK", "PV1||I^\e[2J"]},
        {"value of an unknown field", ["MSH|^~\\&|||||||ACK", "ZPI|\e[2J"]}
      ] do
    describe "viewing control character in #{condition}" do
      setup do
        control_text = Controls.Message.segments(unquote(segments))
        control_environment = Controls.CLI.Environment.holding(control_text)

        result = CLI.run([Controls.CLI.Environment.file_name()], control_environment)

        %{output: IO.iodata_to_binary(result.output)}
      end

      test "displays none", %{output: output} do
        refute output =~ "\e"
      end
    end
  end

  describe "viewing field with many repetitions" do
    setup do
      control_text =
        Controls.Message.segments([
          "MSH|^~\\&|||||||ACK",
          "PID|1||" <> Enum.map_join(1..1000, "~", &"ID#{&1}")
        ])

      control_environment = Controls.CLI.Environment.holding(control_text)

      result = CLI.run([Controls.CLI.Environment.file_name()], control_environment)

      %{output: IO.iodata_to_binary(result.output)}
    end

    test "separates the number from the name", %{output: output} do
      assert output =~ ~r/^     3\[1000\]  Patient Identifier List  ID1000$/m
    end
  end

  describe "viewing several messages on terminal" do
    setup do
      control_text = Controls.Message.text("2.3") <> Controls.Message.text("2.5")
      control_environment = Controls.CLI.Environment.holding(control_text)

      result = CLI.run([Controls.CLI.Environment.file_name()], control_environment)

      %{output: IO.iodata_to_binary(result.output)}
    end

    test "displays each message", %{output: output} do
      message_headers = Regex.scan(~r/^MSH  /m, output)
      expected_count = 2

      assert length(message_headers) == expected_count
    end

    test "separates the messages with a blank line", %{output: output} do
      assert output =~ ~r/\n\nADT\^A01/
    end
  end
end
