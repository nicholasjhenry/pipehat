defmodule Pipehat.Controls.Message do
  @moduledoc """
  The canonical message: the admission of an invented inpatient.

  `text/0` is the raw text of a message, and `example/0` is the message that
  `elixir_hl7` parses from it.
  """

  def version, do: "2.5.1"
  def control_id, do: "MSG00001"

  def text, do: text(version())

  def text(version) do
    segments([
      "MSH|^~\\&|EPIC|GENERAL|LAB|GENERAL|20261215143000||ADT^A01^ADT_A01|#{control_id()}|P|#{version}",
      "EVN|A01|20261215143000",
      "PID|1||12345^^^HOSP^MR~99887^^^CITY^PI||DOE^JANE^Q||19800101|F",
      "PV1|1|I|4W^412^A"
    ])
  end

  def example, do: HL7.new!(text())

  @doc "Joins segments as HL7 does, with a carriage return after each one."
  def segments(lines), do: Enum.map_join(lines, &(&1 <> "\r"))

  defmodule Version do
    @moduledoc "The canonical message with another declared version."

    def example(version), do: version |> Pipehat.Controls.Message.text() |> HL7.new!()
  end
end
