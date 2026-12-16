defmodule Pipehat.Features.CheckMessage.Query do
  @moduledoc "Checks messages against the dictionary of their version."

  alias Pipehat.Features.CheckMessage.MessageCheck
  alias Pipehat.Shared.Conformance
  alias Pipehat.Shared.Dictionary
  alias Pipehat.Shared.LabelledView

  @spec check([HL7.t(), ...]) :: [MessageCheck.t(), ...]
  def check(messages) do
    for {message, number} <- Enum.with_index(messages, 1) do
      {_selection, dictionary} = selected_dictionary = Dictionary.select(message)
      view = LabelledView.build(message, selected_dictionary)
      issues = Conformance.issues(view, dictionary)

      %MessageCheck{
        number: number,
        view: LabelledView.mark_issues(view, issues),
        issues: issues
      }
    end
  end
end
