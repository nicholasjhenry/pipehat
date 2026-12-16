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
        {["ArrowRight", "ArrowRight", "ArrowLeft"], "MSH-2"}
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
end
