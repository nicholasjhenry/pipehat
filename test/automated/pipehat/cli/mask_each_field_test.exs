defmodule Pipehat.CLI.MaskEachFieldTest do
  # FR-0025 R1 and R2. The lists repeat those of the code on purpose: a field that is
  # lost from the code fails here.
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  @masked_positions %{
    "PID" => [2, 3, 4, 5, 6, 7, 9, 11, 12, 13, 14, 18, 19, 20, 21, 23, 29, 40],
    "NK1" => [2, 4, 5, 6, 12, 13, 16, 26, 30, 31, 32, 33, 37, 38, 40, 41],
    "GT1" => [2, 3, 4, 5, 6, 7, 8, 12, 16, 17, 18, 19, 21, 24, 29, 42, 45, 46, 51, 56],
    "IN1" => [10, 11, 14, 16, 18, 19, 28, 36, 44, 49, 52]
  }

  # Components 24 and 25 are in no data type. A component that is not known is masked.
  @kept_components [
    {"identifier", "PID-3", [3, 4, 5, 6, 7, 8, 9, 10, 12]},
    {"name", "PID-5", [4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14]},
    {"date", "PID-7", [2]},
    {"address", "PID-11", [4, 6, 7, 11, 12, 13, 14, 15, 16, 17, 18, 21, 22]},
    {"phone", "PID-13", [2, 3, 5, 13, 14, 15, 16, 18]},
    {"licence", "PID-20", [2, 3]},
    {"organisation", "NK1-13", [2, 5, 6, 7, 8, 9]},
    {"authorization", "IN1-14", [2, 3]},
    {"text", "PID-23", []}
  ]

  for segment_id <- Map.keys(@masked_positions) do
    describe "masking each field of #{segment_id}" do
      setup do
        fields = Enum.map_join(1..60, "|", &"VALUE#{&1}")

        %{masked_segment: mask_segment("#{unquote(segment_id)}|#{fields}")}
      end

      test "replaces the fields that hold PHI values", %{masked_segment: masked_segment} do
        positions = for n <- 1..60, masked_segment[n] != "VALUE#{n}", do: n
        expected_positions = @masked_positions[unquote(segment_id)]

        assert positions == expected_positions
      end
    end
  end

  for {form, path, expected_components} <- @kept_components do
    describe "masking each component of #{form}" do
      setup do
        path = HL7.Path.new(unquote(path))
        components = Enum.map_join(1..25, "^", &"PART#{&1}")
        delimiters = String.duplicate("|", path.field)

        masked_segment = mask_segment(path.segment <> delimiters <> components)

        %{components: masked_segment[path.field][1]}
      end

      test "keeps the components that identify no person, and no other", %{components: components} do
        positions = for n <- 1..25, components[n] == "PART#{n}", do: n
        expected_components = unquote(expected_components)

        assert positions == expected_components
      end
    end
  end

  defp mask_segment(segment) do
    control_text = Controls.Message.segments(["MSH|^~\\&|||||||ADT^A01", segment])
    control_environment = Controls.CLI.Environment.holding(control_text, terminal?: false)

    result = CLI.run(["--mask", Controls.CLI.Environment.file_name()], control_environment)

    result.output |> IO.iodata_to_binary() |> HL7.new!() |> HL7.get_segments() |> List.last()
  end
end
