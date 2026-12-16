defmodule Pipehat.Features.BrowseMessage.ViewTest do
  # FR-0014 R2, R3, R5, and the key of each feature that follows
  use ExUnit.Case, async: true

  alias Pipehat.Controls
  alias Pipehat.Features.BrowseMessage.View

  describe "displaying browser" do
    setup do
      control_browser = Controls.Browser.example(message_count: 2)
      session = Breeze.Test.start!(View, size: {80, 20}, start_opts: [browser: control_browser])
      on_exit(fn -> Breeze.Test.stop(session) end)

      %{lines: session |> Breeze.Test.render_text!() |> String.split("\n")}
    end

    test "fills the height of the terminal", %{lines: lines} do
      expected_height = 20

      assert length(lines) == expected_height
    end

    test "fits the width of the terminal", %{lines: lines} do
      assert Enum.all?(lines, &(String.length(&1) <= 80))
    end

    test "displays the message", %{lines: [first_line | _lines]} do
      assert first_line =~ "ADT^A01  Admit/visit notification   message 1 of 2"
    end

    test "displays each segment, with a mark at the cursor", %{lines: lines} do
      segment_lines =
        for line <- lines, line =~ ~r/^ [▸ ] (MSH|EVN|PID|PV1)/u, do: String.slice(line, 0, 6)

      expected_segment_lines = [" ▸ MSH", "   EVN", "   PID", "   PV1"]

      assert segment_lines == expected_segment_lines
    end

    test "displays the field under the cursor", %{lines: lines} do
      assert Enum.any?(lines, &(&1 =~ "MSH-1 · Field Separator · ST"))
    end

    test "displays the raw line of the segment", %{lines: lines} do
      assert Enum.any?(lines, &String.starts_with?(&1, "MSH|^~\\&|EPIC|GENERAL|LAB"))
    end

    test "displays the keys", %{lines: lines} do
      assert List.last(lines) =~ "q quit"
    end
  end

  describe "pressing q" do
    setup do
      control_browser = Controls.Browser.example()
      session = Breeze.Test.start!(View, size: {80, 20}, start_opts: [browser: control_browser])
      on_exit(fn -> Breeze.Test.stop(session) end)

      %{reply: Breeze.Test.input(session, "q")}
    end

    test "stops the browser", %{reply: reply} do
      assert elem(reply, 0) == :stop
    end
  end

  for {keys, expected_path} <- [
        {["ArrowDown"], "EVN-1"},
        {["ArrowDown", "ArrowDown", "ArrowUp"], "EVN-1"},
        {["ArrowRight"], "MSH-2"},
        {["ArrowRight", "ArrowRight", "ArrowLeft"], "MSH-2"},
        {["/", "D", "O", "E", "Enter"], "PID-5"},
        {["/", "D", "O", "E", "Escape"], "MSH-1"},
        {["/", "G", "E", "N", "Enter", "n"], "MSH-6"},
        {["/", "Z", "Enter", "ArrowRight"], "MSH-2"}
      ] do
    describe "pressing #{Enum.join(keys, ", ")}" do
      setup do
        control_browser = Controls.Browser.example()
        session = Breeze.Test.start!(View, size: {80, 20}, start_opts: [browser: control_browser])
        on_exit(fn -> Breeze.Test.stop(session) end)

        Enum.each(unquote(keys), &Breeze.Test.input(session, &1))

        %{lines: session |> Breeze.Test.render_text!() |> String.split("\n")}
      end

      test "moves the cursor", %{lines: lines} do
        expected_path = unquote(expected_path)

        assert List.last(lines) =~ ~r/^#{Regex.escape(expected_path)} /
      end
    end
  end

  for {condition, keys, expected_line} <- [
        {"search that is typed", ["/", "D", "q", "n"], "/Dqn   Enter find   Esc cancel"},
        {"search with a space", ["/", "D", " ", "E"], "/D E   Enter find   Esc cancel"},
        {"character that is deleted", ["/", "D", "O", "Backspace"],
         "/D   Enter find   Esc cancel"},
        {"character that a terminal deletes", ["/", "D", "\d"], "/   Enter find   Esc cancel"},
        {"character that a terminal deletes with control",
         ["/", "D", Macro.escape(%{"key" => "Backspace", "ctrlKey" => true})],
         "/   Enter find   Esc cancel"},
        {"control key in a search", ["/", "D", Macro.escape(%{"key" => "a", "ctrlKey" => true})],
         "/D   Enter find   Esc cancel"},
        {"another key in a search", ["/", "D", "ArrowDown"], "/D   Enter find   Esc cancel"},
        {"search that finds nothing", ["/", "Z", "Z", "Enter"], "MSH-1   no match for ZZ"},
        {"repeated search that finds nothing", ["/", "Z", "Enter", "ArrowRight", "n"],
         "MSH-2   no match for Z"}
      ] do
    describe "displaying #{condition}" do
      setup do
        control_browser = Controls.Browser.example()
        session = Breeze.Test.start!(View, size: {80, 20}, start_opts: [browser: control_browser])
        on_exit(fn -> Breeze.Test.stop(session) end)

        Enum.each(unquote(keys), &Breeze.Test.input(session, &1))

        %{lines: session |> Breeze.Test.render_text!() |> String.split("\n")}
      end

      test "is the last line", %{lines: lines} do
        expected_line = unquote(expected_line)

        assert lines |> List.last() |> String.trim_trailing() == expected_line
      end
    end
  end

  describe "pressing y" do
    setup do
      test_process = self()

      control_options = [
        browser: %{Controls.Browser.example() | cursor: HL7.Path.new("PID-3[2]")},
        copy: &send(test_process, {:copied, &1})
      ]

      session = Breeze.Test.start!(View, size: {80, 20}, start_opts: control_options)
      on_exit(fn -> Breeze.Test.stop(session) end)

      Breeze.Test.input(session, "y")

      assert_received {:copied, text}

      %{text: text, lines: session |> Breeze.Test.render_text!() |> String.split("\n")}
    end

    test "copies the path of the cursor", %{text: text} do
      expected_text = "PID-3[2]"

      assert text == expected_text
    end

    test "reports it", %{lines: lines} do
      expected_line = "PID-3[2]   sent PID-3[2] to the clipboard"

      assert lines |> List.last() |> String.trim_trailing() == expected_line
    end
  end

  for {condition, keys} <- [
        {"search that finds nothing", ["/", "Z", "Enter"]},
        {"copy", ["y"]}
      ] do
    describe "pressing key after the notice of #{condition}" do
      setup do
        control_options = [browser: Controls.Browser.example(), copy: fn _text -> :ok end]
        session = Breeze.Test.start!(View, size: {80, 20}, start_opts: control_options)
        on_exit(fn -> Breeze.Test.stop(session) end)

        Enum.each(unquote(keys) ++ ["ArrowRight"], &Breeze.Test.input(session, &1))

        %{lines: session |> Breeze.Test.render_text!() |> String.split("\n")}
      end

      test "displays the keys again", %{lines: lines} do
        expected_line =
          "MSH-2   ←→ field   ↑↓ segment   / search   n next   y copy path   q quit"

        assert lines |> List.last() |> String.trim_trailing() == expected_line
      end
    end
  end

  describe "pressing y in a terminal" do
    setup do
      control_browser = Controls.Browser.example()

      # The session writes to the output of the process that starts it
      output =
        ExUnit.CaptureIO.capture_io(fn ->
          session =
            Breeze.Test.start!(View, size: {80, 20}, start_opts: [browser: control_browser])

          Breeze.Test.input(session, "y")
          Breeze.Test.stop(session)
        end)

      %{output: output}
    end

    test "asks the terminal to fill the clipboard", %{output: output} do
      expected_output = "\e]52;c;TVNILTE=\e\\"

      assert output == expected_output
    end
  end
end
