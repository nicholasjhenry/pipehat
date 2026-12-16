defmodule Pipehat.Features.BrowseMessage.Browser do
  @moduledoc """
  The state of the browser: a labelled view, and a cursor in it.

  The cursor is the path of a field. It is the path of a segment where the segment
  holds no field.

  The browser is searching while the user types the term of a search, and browsing at any
  other time. A notice is what the last key has to report.
  """

  alias Pipehat.Shared.Dictionary
  alias Pipehat.Shared.ElementText
  alias Pipehat.Shared.LabelledView
  alias Pipehat.Shared.LabelledView.LabelledField
  alias Pipehat.Shared.LabelledView.LabelledSegment
  alias Pipehat.Shared.LabelledView.PresentField

  @enforce_keys [:view, :dictionary, :cursor, :message_count, :all_fields?]
  defstruct [
    :view,
    :dictionary,
    :cursor,
    :message_count,
    :all_fields?,
    :last_term,
    :notice,
    state: :browsing
  ]

  @type state :: :browsing | {:searching, term :: String.t()}

  @type t :: %__MODULE__{
          view: LabelledView.t(),
          dictionary: Dictionary.t(),
          cursor: HL7.Path.t(),
          message_count: pos_integer(),
          all_fields?: boolean(),
          last_term: String.t() | nil,
          notice: String.t() | nil,
          state: state()
        }

  @doc """
  Opens a browser on the first of the messages of a file. The empty fields are left out,
  unless all fields are asked for.
  """
  @spec open(LabelledView.t(), message_count :: pos_integer(), all_fields? :: boolean()) :: t()
  def open(view, message_count, all_fields?) do
    view = if all_fields?, do: view, else: LabelledView.hide_empty_fields(view)

    {:exact, dictionary} = Dictionary.select_version(view.version)

    %__MODULE__{
      view: view,
      dictionary: dictionary,
      cursor: entry_path(hd(view.segments)),
      message_count: message_count,
      all_fields?: all_fields?
    }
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
    {cursor, _element} =
      browser |> stops() |> neighbour(&at_cursor?(&1, browser), direction)

    %{browser | cursor: cursor}
  end

  @doc "Starts a search with no term."
  @spec start_search(t()) :: t()
  def start_search(browser), do: %{browser | state: {:searching, ""}}

  @doc "Adds text to the term of a search."
  @spec type(t(), String.t()) :: t()
  def type(%__MODULE__{state: {:searching, term}} = browser, text),
    do: %{browser | state: {:searching, term <> text}}

  @doc "Deletes the last character of the term of a search."
  @spec erase(t()) :: t()
  def erase(%__MODULE__{state: {:searching, term}} = browser),
    do: %{browser | state: {:searching, String.slice(term, 0..-2//1)}}

  @doc "Ends a search, and leaves the cursor where it is."
  @spec cancel_search(t()) :: t()
  def cancel_search(browser), do: %{browser | state: :browsing}

  @doc "Ends a search, and moves the cursor to the next match of its term."
  @spec finish_search(t()) :: t()
  def finish_search(%__MODULE__{state: {:searching, ""}} = browser), do: cancel_search(browser)

  def finish_search(%__MODULE__{state: {:searching, term}} = browser),
    do: repeat_search(%{browser | state: :browsing, last_term: term})

  @doc """
  Moves the cursor to the next match of the last term. After the last field, the search
  goes on from the first one.
  """
  @spec repeat_search(t()) :: t()
  def repeat_search(%__MODULE__{last_term: nil} = browser), do: browser

  def repeat_search(browser) do
    {before, [current | following]} =
      browser |> stops() |> Enum.split_while(&(not at_cursor?(&1, browser)))

    term = String.downcase(browser.last_term)

    case Enum.find(following ++ before ++ [current], &matches?(&1, term)) do
      nil -> notify(browser, "no match for #{browser.last_term}")
      {path, _element} -> %{browser | cursor: path}
    end
  end

  @doc "Reports something to the user, until the next key."
  @spec notify(t(), notice :: String.t()) :: t()
  def notify(browser, notice), do: %{browser | notice: notice}

  @doc "Takes the notice away."
  @spec clear_notice(t()) :: t()
  def clear_notice(browser), do: %{browser | notice: nil}

  @doc "The segment that the cursor is in."
  @spec current_segment(t()) :: LabelledSegment.t()
  def current_segment(browser) do
    Enum.find(browser.view.segments, &same_segment?(&1.path, browser.cursor))
  end

  @doc """
  The components of the field under the cursor, as position, name, and text. The empty
  ones are left out, unless the browser shows all fields. The list is empty where the data
  type has no components.
  """
  @spec current_components(t()) :: [{pos_integer(), name :: String.t() | nil, text :: String.t()}]
  def current_components(browser) do
    field = current_field(browser)
    definitions = component_definitions(browser.dictionary, field.data_type_code)
    elements = elements(field.value)

    if definitions == %{} and not is_map_key(elements, 2) do
      []
    else
      for position <- 1..Enum.max([1 | Map.keys(definitions) ++ Map.keys(elements)]),
          text = ElementText.write(elements[position], :component, browser.view.separators),
          text != "" or (browser.all_fields? and is_map_key(definitions, position)) do
        {position, name(definitions[position]), text}
      end
    end
  end

  defp component_definitions(dictionary, data_type_code) do
    case dictionary.data_types do
      %{^data_type_code => data_type} -> data_type.component_definitions
      _unknown_data_type -> %{}
    end
  end

  defp elements(:empty), do: %{}
  defp elements(%PresentField{element: element}) when is_map(element), do: element
  defp elements(%PresentField{element: element}), do: %{1 => element}

  defp name(nil), do: nil
  defp name(definition), do: definition.name

  @doc "The field under the cursor, or `nil` where the cursor is on a segment."
  @spec current_field(t()) :: LabelledField.t() | nil
  def current_field(browser) do
    Enum.find(current_segment(browser).fields, &(&1.path.path == browser.cursor.path))
  end

  # Each path that the cursor can be on, with the segment or the field that it addresses
  defp stops(browser) do
    Enum.flat_map(browser.view.segments, fn
      %LabelledSegment{fields: []} = segment -> [{segment.path, segment}]
      %LabelledSegment{fields: fields} -> Enum.map(fields, &{&1.path, &1})
    end)
  end

  defp at_cursor?({path, _element}, browser), do: path.path == browser.cursor.path

  defp matches?({path, element}, term) do
    Enum.any?([path.path | searched_texts(element)], fn text ->
      text != nil and text |> String.downcase() |> String.contains?(term)
    end)
  end

  defp searched_texts(%LabelledSegment{name: name}), do: [name]
  defp searched_texts(%LabelledField{value: :empty} = field), do: [LabelledField.name(field)]

  defp searched_texts(%LabelledField{value: value} = field),
    do: [LabelledField.name(field), value.text, value.description]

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
