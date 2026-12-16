defmodule Pipehat.Shared.Dictionary.SelectionTest do
  # FR-0010 R1
  use ExUnit.Case, async: true

  alias Pipehat.Controls
  alias Pipehat.Shared.Dictionary

  describe "selecting dictionary" do
    setup do
      control_message = Controls.Message.Version.example("2.3")

      {selection, dictionary} = Dictionary.select(control_message)

      %{selection: selection, dictionary: dictionary}
    end

    test "is the dictionary of the declared version", %{dictionary: dictionary} do
      version = dictionary.version
      expected_version = "2.3"

      assert version == expected_version
    end

    test "is an exact selection", %{selection: selection} do
      expected_selection = :exact

      assert selection == expected_selection
    end

    test "is the name that the version gives a field", %{dictionary: dictionary} do
      name = dictionary.segment_definitions["PID"].field_definitions[7].name
      expected_name = "Date of Birth"

      assert name == expected_name
    end

    test "is the description that a table gives a coded value", %{dictionary: dictionary} do
      description = dictionary.tables[1].coded_values["F"]
      expected_description = "Female"

      assert description == expected_description
    end

    test "is the name that a data type gives a component", %{dictionary: dictionary} do
      name = dictionary.data_types["XPN"].component_definitions[2].name
      expected_name = "Given Name"

      assert name == expected_name
    end

    test "is the description of a message type", %{dictionary: dictionary} do
      description = dictionary.message_descriptions["ADT_A01"]
      expected_description = "Admit/visit notification"

      assert description == expected_description
    end
  end
end
