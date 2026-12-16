defmodule Pipehat.CLI.MaskTest do
  # FR-0025
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  # Each PHI value holds a letter or a digit that no other part of the message has
  @text Controls.Message.segments([
          "MSH|^~\\&|EPIC|||LAB|2026||ADT^A01|MSG00001|P|2.5.1",
          "PID|1|111|222^3^M10^HOSP&1.2.3&ISO^MR~333^^^CITY^PI||DOE&VAN&DOE^JANE^Q^JR~ROE^JAN|POE|19800101|F|LOE" <>
            "||12 MAIN ST^APT 4^PARIS^ON^K1A0B1^CAN^H||(555)123-4567^PRN^PH^jane@example.org|5559876",
          "NK1|1|ZOE^ANN|SPO|9 ELM ST^^ROME",
          "NTE|1||JANE IS FASTING",
          "GT1|1|444|MOE^TIM|||||19700202",
          "IN1|1|PLAN||||||||||||||KOE^SAM||19600303||||||||||||||||||PN-555|||||||||||||888",
          "IN1|2|PLAN||||||||||||||JOE^KIM"
        ])

  describe "masking message" do
    setup do
      control_environment = Controls.CLI.Environment.holding(@text, terminal?: false)

      result = CLI.run(["--mask", Controls.CLI.Environment.file_name()], control_environment)

      output = IO.iodata_to_binary(result.output)

      %{
        status: result.status,
        error: IO.iodata_to_binary(result.error),
        message: HL7.new!(output),
        lines: String.split(output, "\r")
      }
    end

    test "is a success", %{status: status} do
      expected_status = 0

      assert status == expected_status
    end

    test "reports that other text is not masked", %{error: error} do
      assert error =~ "Only PID, NK1, GT1, and IN1 are masked"
    end

    for path <- ~w(PID-2 PID-3.1 PID-3.2 PID-3[2].1 PID-5.1.1 PID-5.1.2 PID-5.1.3 PID-5.2 PID-5.3
                   PID-5[2].1 PID-5[2].2 PID-6 PID-7 PID-9 PID-11.1 PID-11.2 PID-11.3 PID-11.5
                   PID-13.1 PID-13.4 PID-14 NK1-2.1 NK1-2.2 NK1-4.1 NK1-4.3 GT1-2 GT1-3.1 GT1-8
                   IN1-16.1 IN1-18 IN1-36 IN1-49 IN1[2]-16.1 IN1[2]-16.2) do
      test "replaces #{path}", %{message: message} do
        path = HL7.Path.new(unquote(path))
        value = HL7.get(message, path)
        original_value = @text |> HL7.new!() |> HL7.get(path)

        refute value in [nil, "", original_value]
      end
    end

    for path <-
          ~w(PID-1 PID-3.3 PID-3.4 PID-3.5 PID-3[2].4 PID-5.4 PID-8 PID-11.4 PID-11.6 PID-11.7
                   PID-13.2 PID-13.3 NK1-3 IN1-2) do
      test "keeps #{path}", %{message: message} do
        path = HL7.Path.new(unquote(path))
        value = HL7.get(message, path)
        expected_value = @text |> HL7.new!() |> HL7.get(path)

        assert value == expected_value
      end
    end

    test "keeps the other segments", %{lines: lines} do
      assert Enum.filter(lines, &(&1 =~ ~r/^(MSH|NTE)/)) == [
               "MSH|^~\\&|EPIC|||LAB|2026||ADT^A01|MSG00001|P|2.5.1",
               "NTE|1||JANE IS FASTING"
             ]
    end

    test "gives the same family name the same fake", %{message: message} do
      assert HL7.get(message, HL7.Path.new("PID-5.1.1")) ==
               HL7.get(message, HL7.Path.new("PID-5.1.3"))
    end
  end

  describe "masking message with line that belongs to no segment" do
    setup do
      control_text = "PID|1||222" <> "\r" <> "JANE DOE CALLED" <> "\r"

      control_environment =
        Controls.CLI.Environment.holding(
          "MSH|^~\\&|||||2026||ADT^A01|1|P|2.5.1\r" <> control_text,
          terminal?: false
        )

      result = CLI.run(["--mask", Controls.CLI.Environment.file_name()], control_environment)

      %{
        output: IO.iodata_to_binary(result.output),
        error: IO.iodata_to_binary(result.error)
      }
    end

    test "leaves the line out", %{output: output} do
      refute output =~ "JANE"
    end

    test "reports the line", %{error: error} do
      assert error =~ "1 line that belongs to no message is left out"
    end
  end

  for {condition, masking_key} <- [
        {"no masking key", nil},
        {"short masking key", Controls.MaskingKey.Short.example()},
        {"short masking key of more bytes", "ééééééééé"}
      ] do
    describe "masking message with #{condition}" do
      setup do
        control_environment =
          Controls.CLI.Environment.example(masking_key: unquote(masking_key))

        result = CLI.run(["--mask", Controls.CLI.Environment.file_name()], control_environment)

        %{
          status: result.status,
          output: IO.iodata_to_binary(result.output),
          error: IO.iodata_to_binary(result.error)
        }
      end

      test "is a failure to run", %{status: status} do
        expected_status = 2

        assert status == expected_status
      end

      test "prints no message", %{output: output} do
        expected_output = ""

        assert output == expected_output
      end

      test "reports the variable", %{error: error} do
        assert error =~ "PIPEHAT_MASK_KEY"
      end
    end
  end
end
