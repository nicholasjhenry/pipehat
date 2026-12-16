defmodule Pipehat.Shared.Dictionary.SelectionUnknownVersionTest do
  # FR-0010 R2, R3
  use ExUnit.Case, async: true

  alias Pipehat.Controls
  alias Pipehat.Shared.Dictionary

  for {condition, version, expected_version, expected_selection} <- [
        {"a version above every known version", "2.8", "2.7.1", {:nearest, "2.8"}},
        {"a version between two known versions", "2.5.2", "2.5.1", {:nearest, "2.5.2"}},
        {"a version below every known version", "2.0", "2.1", {:nearest, "2.0"}},
        {"an empty version", "", "2.5.1", :default},
        {"a version that is a word", "latest", "2.5.1", :default}
      ] do
    describe "selecting dictionary for #{condition}" do
      setup do
        control_message = Controls.Message.Version.example(unquote(version))

        {selection, dictionary} = Dictionary.select(control_message)

        %{selection: selection, dictionary: dictionary}
      end

      test "is the dictionary of #{expected_version}", %{dictionary: dictionary} do
        version = dictionary.version
        expected_version = unquote(expected_version)

        assert version == expected_version
      end

      test "is reported as not exact", %{selection: selection} do
        expected_selection = unquote(Macro.escape(expected_selection))

        assert selection == expected_selection
      end
    end
  end
end
