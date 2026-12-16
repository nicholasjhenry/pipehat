defmodule Pipehat.Features.BrowseMessage.RawLineTest do
  # FR-0018. The text above the marks is what the browser underlines.
  use ExUnit.Case, async: true

  alias BackBreeze.Utils
  alias Pipehat.Controls
  alias Pipehat.Features.BrowseMessage.Screen

  @long_text String.duplicate("X", 500)

  for {condition, segment, path, expected_start, expected_text} <- [
        {"field", "PID|1||5~6||DOE^J", "PID-5", "PID|1||5~6||", "DOE^J"},
        {"first repetition", "PID|1||5~678||DOE^J", "PID-3", "PID|1||", "5"},
        {"second repetition", "PID|1||5~678||DOE^J", "PID-3[2]", "PID|1||5~", "678"},
        {"last field", "PID|1||5", "PID-3", "PID|1||", "5"},
        {"empty field", "PID|1||5", "PID-2", "PID|1|", "|"},
        {"field after the end", "PID|1||5", "PID-5", "PID|1||5", " "},
        {"field separator", "PID|1", "MSH-1", "MSH", "|"},
        {"encoding characters", "PID|1", "MSH-2", "MSH|", "^~\\&"},
        {"field of the header", "PID|1", "MSH-9", "MSH|^~\\&|||||||", "ACK"},
        {"segment", "PID", "PID", "", "PID"},
        {"control character", "PID|1\e||5", "PID-1", "PID|", "1�"},
        {"text after wide characters", "PID|日本||5", "PID-3", "PID|日本||", "5"},
        {"wide characters", "PID|日本||5", "PID-1", "PID|", "日本"},
        {"field after a long field", "PID|#{@long_text}||DOE|1", "PID-3", "XXXXXXXX||", "DOE"},
        {"field after a wide character that is cut", "PID|#{String.duplicate("日", 100)}A||DOE|1",
         "PID-3", " 日日日A||", "DOE"},
        {"field longer than the terminal", "PID|1||#{@long_text}", "PID-3", "PID|1||",
         String.duplicate("X", 73)}
      ] do
    describe "underlining #{condition}" do
      setup do
        control_text = Controls.Message.segments(["MSH|^~\\&|||||||ACK", unquote(segment)])
        control_browser = Controls.Browser.example(text: control_text, all_fields?: true)
        control_browser = %{control_browser | cursor: HL7.Path.new(unquote(path))}

        [_rule, raw_line, marks, _second_rule, _keys] =
          control_browser |> Screen.lines(80, 20) |> Enum.take(-5)

        %{raw_line: raw_line, marks: marks}
      end

      test "displays the text", %{raw_line: raw_line} do
        expected_line = String.trim_trailing(unquote(expected_start) <> unquote(expected_text))

        assert String.starts_with?(raw_line, expected_line)
      end

      test "marks each column of it", %{marks: marks} do
        expected_marks =
          String.duplicate(" ", Utils.string_length(unquote(expected_start))) <>
            String.duplicate("▔", Utils.string_length(unquote(expected_text)))

        assert marks == expected_marks
      end
    end
  end
end
