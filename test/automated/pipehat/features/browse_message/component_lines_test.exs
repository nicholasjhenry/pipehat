defmodule Pipehat.Features.BrowseMessage.ComponentLinesTest do
  # FR-0017. The panel of the field starts after the column of the segments.
  use ExUnit.Case, async: true

  alias Pipehat.Controls
  alias Pipehat.Features.BrowseMessage.Screen

  @panel_column 16

  for {condition, segment, path, all_fields?, expected_lines} <- [
        {"value with components", "PID|||||DOE^^Q", "PID-5", false,
         [
           "PID-5 · Patient Name · XPN",
           "",
           ".1  Family Name                                           DOE",
           ".3  Second and Further Given Names or Initials Thereof    Q"
         ]},
        {"value with one component of several", "PID|||5", "PID-3", false,
         ["PID-3 · Patient Identifier List · CX", "", ".1  ID Number    5"]},
        {"component with subcomponents", "PID|||5^^^HOSP&1&L", "PID-3", false,
         [
           "PID-3 · Patient Identifier List · CX",
           "",
           ".1  ID Number              5",
           ".4  Assigning Authority    HOSP&1&L"
         ]},
        {"all components", "DG1||||||||||||||||||||1^2", "DG1-20", true,
         [
           "DG1-20 · Diagnosis Identifier · EI",
           "",
           ".1  Entity Identifier    1",
           ".2  Namespace ID         2",
           ".3  Universal ID",
           ".4  Universal ID Type"
         ]},
        {"component that is not defined", "DG1||||||||||||||||||||1^^^^5", "DG1-20", false,
         [
           "DG1-20 · Diagnosis Identifier · EI",
           "",
           ".1  Entity Identifier    1",
           ".5                       5"
         ]},
        {"observation of a declared data type", "OBX||CE|||A^B", "OBX-5", false,
         ["OBX-5 · Observation Value · CE", "", ".1  Identifier    A", ".2  Text          B"]},
        {"code with a description", "PID||||||||||2106-3^White", "PID-10", false,
         [
           "PID-10 · Race · CE",
           "",
           ".1  Identifier    2106-3",
           ".2  Text          White",
           "",
           "(White)"
         ]},
        {"value with no component", "PID||||||||F", "PID-8", false,
         ["PID-8 · Administrative Sex · IS", "", "F", "(Female)"]},
        {"more components than lines", "PID|||||A^B^C^D^E^F^G^H^I", "PID-5", false,
         [
           "PID-5 · Patient Name · XPN",
           "",
           ".1  Family Name                                           A",
           ".2  Given Name                                            B",
           ".3  Second and Further Given Names or Initials Thereof    C",
           ".4  Suffix                                                D",
           ".5  Prefix                                                E",
           ".6  Degree                                                F",
           ".7  Name Type Code                                        G",
           "… more"
         ]}
      ] do
    describe "displaying #{condition}" do
      setup do
        control_text = Controls.Message.segments(["MSH|^~\\&|||||||ACK", unquote(segment)])

        control_browser =
          Controls.Browser.example(text: control_text, all_fields?: unquote(all_fields?))

        control_browser = %{control_browser | cursor: HL7.Path.new(unquote(path))}

        panel_lines =
          control_browser
          |> Screen.lines(100, 16)
          |> Enum.slice(1, 10)
          |> Enum.map(&(&1 |> String.slice(@panel_column..-1//1) |> String.trim_trailing()))

        %{panel_lines: panel_lines}
      end

      test "lists them in the panel of the field", %{panel_lines: panel_lines} do
        expected_lines = unquote(expected_lines)
        expected_blank_lines = List.duplicate("", 10 - length(expected_lines))

        assert panel_lines == expected_lines ++ expected_blank_lines
      end
    end
  end
end
