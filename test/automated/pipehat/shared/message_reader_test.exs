defmodule Pipehat.Shared.MessageReaderTest do
  use ExUnit.Case, async: true

  alias Pipehat.Controls
  alias Pipehat.Shared.MessageReader

  control_text = Controls.Message.text()

  for {condition, text, expected_count} <- [
        {"segments that end with a carriage return", control_text, 1},
        {"segments that end with a line feed", String.replace(control_text, "\r", "\n"), 1},
        {"segments that end with both", String.replace(control_text, "\r", "\r\n"), 1},
        {"MLLP framing", "\v" <> control_text <> <<0x1C, ?\r>>, 1},
        {"a byte order mark", <<0xEF, 0xBB, 0xBF>> <> control_text, 1},
        {"two messages", control_text <> control_text, 2},
        {"two messages with a blank line between them",
         control_text <> "\r\n\r\n" <> control_text, 2},
        {"the headers and trailers of a batch",
         "FHS|^~\\&|EPIC\rBHS|^~\\&|EPIC\r" <> control_text <> "BTS|1\rFTS|1\r", 1}
      ] do
    describe "reading messages of text with #{condition}" do
      setup do
        {:ok, messages, _source} = MessageReader.read(unquote(text))

        %{messages: messages}
      end

      test "is each message", %{messages: messages} do
        expected_messages = List.duplicate(Controls.Message.example(), unquote(expected_count))

        assert messages == expected_messages
      end
    end
  end

  for {condition, text, expected_count} <- [
        {"no other line", control_text, 0},
        {"lines before the first message", "PID|1||222\rhello\r" <> control_text, 2},
        {"segments of a batch", "FHS|^~\\&\rBHS|^~\\&\r" <> control_text <> "BTS|1\r", 3},
        {"line that starts as a batch segment does", control_text <> "BTS JANE DOE\r", 1},
        {"rest of a value with a line feed", control_text <> "daily at night\r", 1}
      ] do
    describe "counting left out lines of text with #{condition}" do
      setup do
        {:ok, _messages, source} = MessageReader.read(unquote(text))

        %{left_out_lines: source.left_out_lines}
      end

      test "is the number of lines", %{left_out_lines: left_out_lines} do
        expected_count = unquote(expected_count)

        assert left_out_lines == expected_count
      end
    end
  end

  for {condition, mark} <- [
        {"Latin-1", ""},
        {"Latin-1 with a byte order mark", <<0xEF, 0xBB, 0xBF>>}
      ] do
    describe "reading messages of text in #{condition}" do
      setup do
        latin1_text =
          Controls.Message.text()
          |> String.replace("DOE", "ROY-CÔTÉ")
          |> :unicode.characters_to_binary(:utf8, :latin1)

        {:ok, [message], _source} = MessageReader.read(unquote(mark) <> latin1_text)

        %{message: message}
      end

      test "is the text in UTF-8", %{message: message} do
        family_name = HL7.get(message, HL7.Path.new("PID-5.1"))
        expected_family_name = "ROY-CÔTÉ"

        assert family_name == expected_family_name
      end
    end
  end
end
