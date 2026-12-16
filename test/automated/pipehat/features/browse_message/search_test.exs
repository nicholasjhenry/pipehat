defmodule Pipehat.Features.BrowseMessage.SearchTest do
  # FR-0019
  use ExUnit.Case, async: true

  alias Pipehat.Controls
  alias Pipehat.Features.BrowseMessage.Browser

  for {condition, cursor, term, expected_path} <- [
        {"value", "MSH-1", "doe", "PID-5"},
        {"path", "MSH-1", "pv1-2", "PV1-2"},
        {"name", "MSH-1", "BIRTH", "PID-7"},
        {"description", "MSH-1", "inpat", "PV1-2"},
        {"later repetition", "MSH-1", "99887", "PID-3[2]"},
        {"match before the cursor", "PV1-2", "evn-1", "EVN-1"},
        {"match at the cursor and after it", "MSH-4", "general", "MSH-6"},
        {"match at the cursor only", "PID-5", "doe", "PID-5"},
        {"no match", "PV1-2", "zzz", "PV1-2"},
        {"no term", "PV1-2", "", "PV1-2"}
      ] do
    describe "searching #{condition}" do
      setup do
        control_browser = %{Controls.Browser.example() | cursor: HL7.Path.new(unquote(cursor))}

        browser =
          control_browser
          |> Browser.start_search()
          |> Browser.type(unquote(term))
          |> Browser.finish_search()

        %{browser: browser}
      end

      test "moves the cursor to the next match", %{browser: browser} do
        expected_path = unquote(expected_path)

        assert browser.cursor.path == expected_path
      end

      test "ends the search", %{browser: browser} do
        expected_state = :browsing

        assert browser.state == expected_state
      end
    end
  end

  describe "repeating search" do
    setup do
      control_browser =
        Controls.Browser.example()
        |> Browser.start_search()
        |> Browser.type("general")
        |> Browser.finish_search()

      %{browser: Browser.repeat_search(control_browser)}
    end

    test "moves the cursor to the match after the first", %{browser: browser} do
      expected_path = "MSH-6"

      assert browser.cursor.path == expected_path
    end
  end

  describe "repeating search that was not made" do
    setup do
      %{browser: Browser.repeat_search(Controls.Browser.example())}
    end

    test "leaves the cursor", %{browser: browser} do
      expected_path = "MSH-1"

      assert browser.cursor.path == expected_path
    end
  end
end
