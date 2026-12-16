defmodule Pipehat.Features.BrowseMessage.Browser do
  @moduledoc """
  The state of the browser: a labelled view, and a cursor in it.

  The cursor is the path of a field. It is the path of a segment where the segment
  holds no field.
  """

  alias Pipehat.Shared.LabelledView
  alias Pipehat.Shared.LabelledView.LabelledField
  alias Pipehat.Shared.LabelledView.LabelledSegment

  @enforce_keys [:view, :cursor, :message_count]
  defstruct [:view, :cursor, :message_count]

  @type t :: %__MODULE__{
          view: LabelledView.t(),
          cursor: HL7.Path.t(),
          message_count: pos_integer()
        }

  @doc """
  Opens a browser on the first of the messages of a file. The empty fields are left out,
  unless all fields are asked for.
  """
  @spec open(LabelledView.t(), message_count :: pos_integer(), all_fields? :: boolean()) :: t()
  def open(view, message_count, all_fields?) do
    view = if all_fields?, do: view, else: LabelledView.hide_empty_fields(view)

    %__MODULE__{view: view, cursor: entry_path(hd(view.segments)), message_count: message_count}
  end

  @doc "The segment that the cursor is in."
  @spec current_segment(t()) :: LabelledSegment.t()
  def current_segment(browser) do
    Enum.find(browser.view.segments, &same_segment?(&1.path, browser.cursor))
  end

  @doc "The field under the cursor, or `nil` where the cursor is on a segment."
  @spec current_field(t()) :: LabelledField.t() | nil
  def current_field(browser) do
    Enum.find(current_segment(browser).fields, &(&1.path == browser.cursor))
  end

  # The path of the first field, or of the segment itself
  defp entry_path(%LabelledSegment{fields: [first_field | _fields]}), do: first_field.path
  defp entry_path(%LabelledSegment{path: path}), do: path

  defp same_segment?(path, cursor) do
    path.segment == cursor.segment and path.segment_number == cursor.segment_number
  end
end
