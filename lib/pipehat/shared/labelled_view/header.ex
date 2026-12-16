defmodule Pipehat.Shared.LabelledView.Header do
  @moduledoc """
  The summary of a message. A value is `nil` where the message does not hold it, or
  holds the HL7 null, and `version` is the one that the message declares.
  """

  alias Pipehat.Shared.Dictionary

  @enforce_keys [
    :message_type,
    :description,
    :version,
    :sending_application,
    :receiving_application,
    :time,
    :control_id
  ]
  defstruct @enforce_keys

  @type t :: %__MODULE__{
          message_type: String.t(),
          description: String.t() | nil,
          version: String.t() | nil,
          sending_application: String.t() | nil,
          receiving_application: String.t() | nil,
          time: String.t() | nil,
          control_id: String.t() | nil
        }

  @spec build(HL7.t(), Dictionary.t()) :: t()
  def build(message, dictionary) do
    message_code = first_part(message, "MSH-9.1!")
    trigger_event = first_part(message, "MSH-9.2!")

    %__MODULE__{
      message_type: [message_code, trigger_event] |> Enum.reject(&is_nil/1) |> Enum.join("^"),
      description:
        dictionary.message_descriptions["#{message_code}_#{trigger_event}"] ||
          dictionary.message_descriptions[message_code],
      version: first_part(message, "MSH-12!"),
      sending_application: first_part(message, "MSH-3!"),
      receiving_application: first_part(message, "MSH-5!"),
      time: first_part(message, "MSH-7!"),
      control_id: first_part(message, "MSH-10!")
    }
  end

  defp first_part(message, path) do
    case HL7.get(message, HL7.Path.new(path)) do
      empty when empty in ["", "\"\""] -> nil
      text_or_nil -> text_or_nil
    end
  end
end
