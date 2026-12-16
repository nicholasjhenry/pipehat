defmodule Pipehat.Features.MaskMessage.PHIFields do
  @moduledoc """
  The fields that hold the PHI values of a message: the names, identifiers, birth
  and death dates, addresses, and phone numbers of the patient, the next of kin, the
  guarantor, and the insured person.

  PHI can also be in other segments, such as NTE, OBX, PV1, and MRG. This list does
  not hold them.
  """

  alias Pipehat.Features.MaskMessage.FakeValue

  @type form ::
          :identifier
          | :licence
          | :authorization
          | :name
          | :date
          | :address
          | :phone
          | :organisation
          | :text

  @fields %{
    "PID" => %{
      identifier: [2, 3, 4, 18, 19, 21],
      licence: [20],
      name: [5, 6, 9],
      date: [7, 29],
      address: [11],
      phone: [13, 14, 40],
      text: [12, 23]
    },
    "NK1" => %{
      identifier: [12, 33, 37],
      name: [2, 26, 30],
      date: [16],
      address: [4, 32],
      phone: [5, 6, 31, 40, 41],
      organisation: [13],
      text: [38]
    },
    "GT1" => %{
      identifier: [2, 12, 19, 29],
      name: [3, 4, 16, 42, 45],
      date: [8, 24],
      address: [5, 17],
      phone: [6, 7, 18, 46],
      organisation: [21, 51],
      text: [56]
    },
    "IN1" => %{
      identifier: [10, 28, 36, 49],
      authorization: [14],
      name: [16],
      date: [18],
      address: [19, 44],
      organisation: [11],
      text: [52]
    }
  }

  # The components whose fake value is not plain text
  @kinds %{
    name: %{1 => :family_name, 2 => :given_name, 3 => :given_name, 15 => :given_name},
    date: %{1 => :date}
  }

  # The components that say what a value is, such as its type or the authority that gave
  # it, and not who the person is. Every other component is masked, also one that the
  # standard does not define.
  @kept_components %{
    identifier: [3, 4, 5, 6, 7, 8, 9, 10, 12],
    licence: [2, 3],
    authorization: [2, 3],
    name: [4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14],
    date: [2],
    address: [4, 6, 7, 11, 12, 13, 14, 15, 16, 17, 18, 21, 22],
    phone: [2, 3, 5, 13, 14, 15, 16, 18],
    organisation: [2, 5, 6, 7, 8, 9],
    text: []
  }

  @forms for {segment_id, fields_by_form} <- @fields,
             {form, positions} <- fields_by_form,
             position <- positions,
             into: %{},
             do: {{segment_id, position}, form}

  @doc "The form of a field that holds PHI values. A field that holds none is an error."
  @spec fetch_form(segment_id :: String.t(), position :: pos_integer()) :: {:ok, form()} | :error
  def fetch_form(segment_id, position), do: Map.fetch(@forms, {segment_id, position})

  @doc "The kind of the fake value of a component, or `:kept` for one that is not masked."
  @spec component_kind(form(), position :: pos_integer()) :: FakeValue.kind() | :kept
  def component_kind(form, position) do
    if position in @kept_components[form], do: :kept, else: @kinds[form][position] || :text
  end
end
