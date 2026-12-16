defmodule Pipehat.Features.CompareMessages.Renderer do
  @moduledoc "Writes differences as text, with a line for the value of each message."

  alias Pipehat.Features.CompareMessages.Difference

  @spec render([Difference.t()]) :: iodata()
  def render(differences) do
    for difference <- differences do
      [
        [difference.path.path, "\n"],
        value("  - ", difference.left_value),
        value("  + ", difference.right_value)
      ]
    end
  end

  defp value(_mark, nil), do: []
  defp value(mark, value), do: [mark, value, "\n"]
end
