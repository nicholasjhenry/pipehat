defmodule Pipehat.Features.CheckMessage.MessageCheck do
  @moduledoc """
  The conformance issues of one message, with its number in the file. Each field of the
  view holds its own issues too.
  """

  alias Pipehat.Shared.ConformanceIssue
  alias Pipehat.Shared.LabelledView

  @enforce_keys [:number, :view, :issues]
  defstruct [:number, :view, :issues]

  @type t :: %__MODULE__{
          number: pos_integer(),
          view: LabelledView.t(),
          issues: [ConformanceIssue.t()]
        }
end
