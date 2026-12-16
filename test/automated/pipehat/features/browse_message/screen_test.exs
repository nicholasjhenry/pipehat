defmodule Pipehat.Features.BrowseMessage.ScreenTest do
  # FR-0014 R2, FR-0018 R5, FR-0019 R1
  use ExUnit.Case, async: true

  alias Pipehat.Controls
  alias Pipehat.Features.BrowseMessage.Browser
  alias Pipehat.Features.BrowseMessage.Screen

  @header "MSH|^~\\&|||||||ACK"

  for {condition, segments, path} <- [
        {"message type", ["MSH|^~\\&|||||||ACK^\e[2J"], "MSH-1"},
        {"data type of an observation", [@header, "OBX||\e[2JZ|||A"], "OBX-5"},
        {"value", [@header, "PID||||||||F\e[2J"], "PID-8"},
        {"component", [@header, "PID|||||DOE^\e[2J"], "PID-5"}
      ] do
    describe "drawing control character in #{condition}" do
      setup do
        control_text = Controls.Message.segments(unquote(segments))
        control_browser = Controls.Browser.example(text: control_text)
        control_browser = %{control_browser | cursor: HL7.Path.new(unquote(path))}

        %{text: control_browser |> Screen.lines(80, 20) |> Enum.join("\n")}
      end

      test "shows a replacement", %{text: text} do
        assert text =~ "�[2J"
      end

      test "sends none to the terminal", %{text: text} do
        refute text =~ "\e"
      end
    end
  end

  for {condition, segment, path, expected_lines} <- [
        {"value wider than the panel", "PID||||||||#{String.duplicate("X", 70)}", "PID-8",
         [String.duplicate("X", 64), "XXXXXX"]},
        {"empty field", "PID|||||||2026", "PID-8", ["(empty)", ""]},
        {"segment with no field", "ZPI", "ZPI", ["This segment holds no value.", ""]}
      ] do
    describe "drawing #{condition}" do
      setup do
        control_text = Controls.Message.segments([@header, unquote(segment)])
        control_browser = Controls.Browser.example(text: control_text, all_fields?: true)
        control_browser = %{control_browser | cursor: HL7.Path.new(unquote(path))}

        panel_lines =
          control_browser
          |> Screen.lines(80, 20)
          |> Enum.slice(3, 2)
          |> Enum.map(&(&1 |> String.slice(16..-1//1) |> String.trim_trailing()))

        %{panel_lines: panel_lines}
      end

      test "fills the panel", %{panel_lines: panel_lines} do
        expected_lines = unquote(expected_lines)

        assert panel_lines == expected_lines
      end
    end
  end

  describe "drawing more segments than lines" do
    setup do
      control_text = Controls.Message.segments([@header | List.duplicate("NTE|1", 50)])
      control_browser = Controls.Browser.example(text: control_text)
      control_browser = %{control_browser | cursor: HL7.Path.new("NTE[40]-1")}

      %{lines: Screen.lines(control_browser, 80, 20)}
    end

    test "shows the segment of the cursor", %{lines: lines} do
      expected_mark = " ▸ NTE[40]"

      assert Enum.any?(lines, &String.starts_with?(&1, expected_mark))
    end
  end

  for width <- [1, 5, 8, 10, 12] do
    describe "drawing terminal of #{width} columns" do
      setup do
        control_browser = %{Controls.Browser.example() | cursor: HL7.Path.new("PID-5")}

        %{marks: control_browser |> Screen.lines(unquote(width), 20) |> Enum.at(-3)}
      end

      test "marks the text of the cursor", %{marks: marks} do
        assert marks =~ "▔"
      end

      test "fits the width", %{marks: marks} do
        assert String.length(marks) <= unquote(width)
      end
    end
  end

  describe "drawing search term wider than the terminal" do
    setup do
      control_browser =
        Controls.Browser.example()
        |> Browser.start_search()
        |> Browser.type(String.duplicate("X", 50) <> "END")

      %{last_line: control_browser |> Screen.lines(40, 20) |> List.last()}
    end

    test "shows the end of the term", %{last_line: last_line} do
      expected_line = "/XXXXXXXXXXEND   Enter find   Esc cancel"

      assert last_line == expected_line
    end
  end
end
