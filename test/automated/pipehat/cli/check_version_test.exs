defmodule Pipehat.CLI.CheckVersionTest do
  # FR-0023 R3, R5, R9, R10
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  for {condition, version, segment, expected_output} <- [
        {"a name in 2.6", "2.6", "NK1|1|DOE^JANE", ""},
        {"a name in 2.7.1", "2.7.1", "NK1|1|DOE^JANE", ""},
        {"an identifier in 2.7", "2.7", "MRG|5^^^HOSP^MR", ""},
        {"an organization in 2.6", "2.6", "PD1|||CLINIC^L", ""},
        {"a quantity in 2.4", "2.4", "QRD|20261215|R|I|1|||10^RD|5|DEM|X", ""},
        {"a message structure in 2.3.1", "2.3.1", "PID|1||5||DOE", ""},
        {"no sub-id in 2.3.1", "2.3.1", "OBX|1|ST|1||1||||||F", ""},
        {"a required field and a length in 2.3", "2.3", "PV1||I|WARD-EAST^101^2^HOSP", ""},
        {"a code in 2.3", "2.3", "PV1||Q", "PV1-2  Patient Class: Q is not in table 0004\n"}
      ] do
    describe "checking #{condition}" do
      setup do
        control_header =
          "MSH|^~\\&|||||20261215||ADT^A01^ADT_A01|MSG00001|P|#{unquote(version)}"

        control_text = Controls.Message.segments([control_header, unquote(segment)])
        control_environment = Controls.CLI.Environment.holding(control_text)

        result = CLI.run(["check", Controls.CLI.Environment.file_name()], control_environment)

        %{output: IO.iodata_to_binary(result.output)}
      end

      test "lists the issues that the standard of the version gives", %{output: output} do
        expected_output = unquote(expected_output)

        assert output == expected_output
      end
    end
  end

  for {condition, version, expected_error} <- [
        {"no version", "", "pipehat: message 1 declares no version, and is checked as 2.5.1.\n"},
        {"version 2.3", "2.3",
         "pipehat: message 1 is checked for codes only, because the lengths and the " <>
           "required fields that pipehat holds for version 2.3 are not reliable.\n"},
        {"line that belongs to no message", "2.5.1|\rwrapped text",
         "pipehat: some-message.hl7: 1 line that belongs to no message is left out.\n"}
      ] do
    describe "checking message with #{condition}" do
      setup do
        control_text =
          Controls.Message.segments([
            "MSH|^~\\&|||||20261215||ACK|MSG00001|P|#{unquote(version)}"
          ])

        control_environment = Controls.CLI.Environment.holding(control_text)

        result = CLI.run(["check", Controls.CLI.Environment.file_name()], control_environment)

        %{error: IO.iodata_to_binary(result.error)}
      end

      test "reports it", %{error: error} do
        expected_error = unquote(expected_error)

        assert error == expected_error
      end
    end
  end
end
