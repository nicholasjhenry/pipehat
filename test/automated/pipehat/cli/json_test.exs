defmodule Pipehat.CLI.JSONTest do
  # FR-0008
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  describe "printing JSON of message" do
    setup do
      control_text =
        Controls.Message.segments([
          "MSH|^~\\&|EPIC||LAB||20261215143000||ADT^A01|MSG00001|P|2.8",
          "PID|1||12345^^^HOSP&1.2^~99887||DOE|||F",
          "ZPI|some \"value\"",
          "OBX|1||||A^&^B",
          "OBX|2||||\u009B31m"
        ])

      control_environment = Controls.CLI.Environment.holding(control_text, terminal?: false)

      result = CLI.run(["--json", Controls.CLI.Environment.file_name()], control_environment)

      [json_line, ""] = result.output |> IO.iodata_to_binary() |> String.split("\n")
      object = JSON.decode!(json_line)
      [_header_segment, patient_segment, unknown_segment | observations] = object["segments"]

      %{
        object: object,
        patient_segment: patient_segment,
        unknown_segment: unknown_segment,
        observations: observations,
        json: json_line
      }
    end

    test "holds the name of a segment", %{patient_segment: segment} do
      expected_name = "Patient Identification"

      assert segment["name"] == expected_name
    end

    test "holds the path of each segment of one name", %{observations: observations} do
      paths = Enum.map(observations, & &1["path"])
      expected_paths = ["OBX", "OBX[2]"]

      assert paths == expected_paths
    end

    test "holds null for a component of delimiters only", %{observations: [observation | _rest]} do
      field = Enum.find(observation["fields"], &(&1["path"] == "OBX-5"))
      expected_components = ["A", nil, "B"]

      assert field["components"] == expected_components
    end

    test "holds no control character as it is", %{json: json_line} do
      assert json_line =~ "\\u009B31m"
    end

    test "holds the header", %{object: object} do
      expected_header = %{
        "message_type" => "ADT^A01",
        "description" => "Admit/Visit Notification",
        "version" => "2.8",
        "sending_application" => "EPIC",
        "receiving_application" => "LAB",
        "time" => "20261215143000",
        "control_id" => "MSG00001"
      }

      assert object["header"] == expected_header
    end

    test "holds the version of the dictionary", %{object: object} do
      expected_version = "2.7.1"

      assert object["dictionary_version"] == expected_version
    end

    test "holds the path of each field that has a value", %{patient_segment: segment} do
      paths = Enum.map(segment["fields"], & &1["path"])
      expected_paths = ["PID-1", "PID-3", "PID-3[2]", "PID-5", "PID-8"]

      assert paths == expected_paths
    end

    test "holds the parts of a field", %{patient_segment: segment} do
      field = Enum.find(segment["fields"], &(&1["path"] == "PID-3"))

      expected_field = %{
        "path" => "PID-3",
        "name" => "Patient Identifier List",
        "value" => "12345^^^HOSP&1.2^",
        "components" => ["12345", nil, nil, ["HOSP", "1.2"], nil],
        "description" => nil
      }

      assert field == expected_field
    end

    test "holds the description of a code", %{patient_segment: segment} do
      field = Enum.find(segment["fields"], &(&1["path"] == "PID-8"))
      expected_description = "Female"

      assert field["description"] == expected_description
    end

    test "holds an unknown segment", %{unknown_segment: segment} do
      expected_segment = %{
        "path" => "ZPI",
        "name" => nil,
        "fields" => [
          %{
            "path" => "ZPI-1",
            "name" => nil,
            "value" => "some \"value\"",
            "components" => ["some \"value\""],
            "description" => nil
          }
        ]
      }

      assert segment == expected_segment
    end
  end

  describe "printing JSON of masked message" do
    setup do
      control_environment = Controls.CLI.Environment.example()

      result =
        CLI.run(["--json", "--mask", Controls.CLI.Environment.file_name()], control_environment)

      %{output: IO.iodata_to_binary(result.output)}
    end

    test "holds no PHI value", %{output: output} do
      refute output =~ ~r/DOE|JANE|12345|99887|19800101/
    end
  end

  describe "printing JSON of several messages with empty fields" do
    setup do
      control_text = Controls.Message.text() <> Controls.Message.text()
      control_environment = Controls.CLI.Environment.holding(control_text)

      result =
        CLI.run(["--json", "--all", Controls.CLI.Environment.file_name()], control_environment)

      objects =
        result.output
        |> IO.iodata_to_binary()
        |> String.split("\n", trim: true)
        |> Enum.map(&JSON.decode!/1)

      %{objects: objects}
    end

    test "is an object for each message", %{objects: objects} do
      expected_count = 2

      assert length(objects) == expected_count
    end

    test "holds an empty field", %{objects: [object | _rest]} do
      field =
        object["segments"]
        |> Enum.flat_map(& &1["fields"])
        |> Enum.find(&(&1["path"] == "PID-2"))

      expected_field = %{
        "path" => "PID-2",
        "name" => "Patient ID",
        "value" => nil,
        "components" => [],
        "description" => nil
      }

      assert field == expected_field
    end
  end
end
