defmodule Pipehat.Features.CheckMessage.Renderer do
  @moduledoc "Writes the conformance issues of messages as text, with a line for each one."

  alias Pipehat.Features.CheckMessage.MessageCheck
  alias Pipehat.Shared.ConformanceIssue
  alias Pipehat.Shared.LabelledView
  alias Pipehat.Shared.LabelledView.LabelledField
  alias Pipehat.Shared.TerminalText

  @doc "Writes each issue. A heading names the message where there are several."
  @spec render([MessageCheck.t(), ...]) :: iodata()
  def render([check]), do: issues(check)

  def render(checks) do
    for %MessageCheck{issues: [_issue | _rest]} = check <- checks do
      [heading(check), issues(check)]
    end
  end

  @doc "States each version that a message was checked against and does not declare."
  @spec render_versions([MessageCheck.t(), ...]) :: [String.t()]
  def render_versions(checks) do
    for %MessageCheck{view: %LabelledView{selection: selection} = view} = check <- checks,
        selection != :exact do
      declared_version = TerminalText.printable(view.header.version || "no version")

      "message #{check.number} declares #{version(declared_version)}, and is checked as #{view.version}."
    end
  end

  defp version("no version"), do: "no version"
  defp version(declared_version), do: "version #{declared_version}"

  defp heading(%MessageCheck{number: number, view: %LabelledView{header: header}}) do
    details = Enum.reject([header.message_type, header.control_id], &is_nil/1)

    ["Message #{number}  " <> TerminalText.printable(Enum.join(details, "  ")), "\n"]
  end

  defp issues(%MessageCheck{issues: issues}) do
    for issue <- issues do
      reason = issue |> ConformanceIssue.describe() |> TerminalText.printable()

      [issue.field.path.path, "  ", LabelledField.name(issue.field), ": ", reason, "\n"]
    end
  end
end
