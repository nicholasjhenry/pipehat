defmodule Pipehat.Controls.Browser do
  @moduledoc "The canonical browser: the canonical message, with the cursor on its first field."

  alias Pipehat.Controls
  alias Pipehat.Features.BrowseMessage.Browser
  alias Pipehat.Shared.Dictionary
  alias Pipehat.Shared.LabelledView

  def example(attrs \\ %{}) do
    attrs =
      Enum.into(attrs, %{text: Controls.Message.text(), message_count: 1, all_fields?: false})

    attrs.text
    |> HL7.new!()
    |> LabelledView.build(Dictionary.select_version(Controls.Message.version()))
    |> Browser.open(attrs.message_count, attrs.all_fields?)
  end
end
