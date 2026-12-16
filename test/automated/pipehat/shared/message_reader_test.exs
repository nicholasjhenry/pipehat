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
         control_text <> "\r\n\r\n" <> control_text, 2}
      ] do
    describe "reading messages of text with #{condition}" do
      setup do
        {:ok, messages} = MessageReader.read(unquote(text))

        %{messages: messages}
      end

      test "is each message", %{messages: messages} do
        expected_messages = List.duplicate(Controls.Message.example(), unquote(expected_count))

        assert messages == expected_messages
      end
    end
  end

  describe "reading messages of text in Latin-1" do
    setup do
      control_text =
        Controls.Message.text()
        |> String.replace("DOE", "ROY-CÔTÉ")
        |> :unicode.characters_to_binary(:utf8, :latin1)

      {:ok, [message]} = MessageReader.read(control_text)

      %{message: message}
    end

    test "is the text in UTF-8", %{message: message} do
      family_name = HL7.get(message, HL7.Path.new("PID-5.1"))
      expected_family_name = "ROY-CÔTÉ"

      assert family_name == expected_family_name
    end
  end
end
