defmodule Pipehat.Features.CheckMessage.Renderer do
  @moduledoc "Writes the conformance issues of messages as text, with a line for each one."

  alias Pipehat.Features.CheckMessage.MessageCheck
  alias Pipehat.Shared.Conformance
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

  @doc """
  States each version that a message was checked against and does not declare, and each
  message that was checked for codes only.
  """
  @spec render_versions([MessageCheck.t(), ...]) :: [String.t()]
  def render_versions(checks) do
    Enum.flat_map(checks, &(substituted_version(&1) ++ codes_only(&1)))
  end

  defp substituted_version(%MessageCheck{view: %LabelledView{selection: :exact}}), do: []

  defp substituted_version(%MessageCheck{view: view, number: number}) do
    declared_version = TerminalText.printable(view.header.version || "no version")

    [
      "message #{number} declares #{version(declared_version)}, and is checked as #{view.version}."
    ]
  end

  defp codes_only(%MessageCheck{view: view, number: number}) do
    if Conformance.codes_only?(view.version) do
      [
        "message #{number} is checked for codes only, because the lengths and the required " <>
          "fields that pipehat holds for version #{view.version} are not reliable."
      ]
    else
      []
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
