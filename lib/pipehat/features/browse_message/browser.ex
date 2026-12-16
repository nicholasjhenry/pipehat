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

  @typedoc "Where a move goes to from the cursor, in the order of the message."
  @type direction :: :next | :previous

  @doc "Moves the cursor to the first field of the segment beside the current one."
  @spec move_to_segment(t(), direction()) :: t()
  def move_to_segment(browser, direction) do
    current_segment = current_segment(browser)
    segment = neighbour(browser.view.segments, &(&1 == current_segment), direction)

    %{browser | cursor: entry_path(segment)}
  end

  @doc "Moves the cursor to the field beside the current one, also into another segment."
  @spec move_to_field(t(), direction()) :: t()
  def move_to_field(browser, direction) do
    cursor = browser |> stops() |> neighbour(&(&1.path == browser.cursor.path), direction)

    %{browser | cursor: cursor}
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

  # Each path that the cursor can be on
  defp stops(browser) do
    Enum.flat_map(browser.view.segments, fn
      %LabelledSegment{fields: []} = segment -> [segment.path]
      %LabelledSegment{fields: fields} -> Enum.map(fields, & &1.path)
    end)
  end

  # The path of the first field, or of the segment itself
  defp entry_path(%LabelledSegment{fields: [first_field | _fields]}), do: first_field.path
  defp entry_path(%LabelledSegment{path: path}), do: path

  # The element beside the current one, or the current one where there is none
  defp neighbour(elements, current?, direction) do
    elements = if direction == :next, do: elements, else: Enum.reverse(elements)
    [current | following] = Enum.drop_while(elements, &(not current?.(&1)))

    List.first(following, current)
  end

  defp same_segment?(path, cursor) do
    path.segment == cursor.segment and path.segment_number == cursor.segment_number
  end
end
