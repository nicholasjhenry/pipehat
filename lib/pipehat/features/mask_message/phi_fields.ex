defmodule Pipehat.Features.MaskMessage.PHIFields do
  @moduledoc """
  The fields that hold the PHI values of a message: the names, identifiers, birth
  and death dates, addresses, and phone numbers of the patient, the next of kin, the
  guarantor, and the insured person.

  PHI can also be in other segments, such as NTE, OBX, PV1, and MRG. This list does
  not hold them.
  """

  alias Pipehat.Features.MaskMessage.FakeValue

  @type form :: :identifier | :name | :date | :address | :phone | :organisation | :text

  @fields %{
    "PID" => %{
      identifier: [2, 3, 4, 18, 19, 20, 21],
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
      identifier: [10, 36, 49],
      name: [16],
      date: [18],
      address: [19, 44],
      organisation: [11],
      text: [52]
    }
  }

  # The components that identify a person, with the kind of each fake value. The other
  # components say what the value is, such as its type or the authority that gave it.
  @components %{
    identifier: %{1 => :text, 2 => :text},
    name: %{1 => :family_name, 2 => :given_name, 3 => :given_name, 15 => :given_name},
    date: %{1 => :date},
    address: Map.new([1, 2, 3, 5, 8, 9, 10, 19, 20], &{&1, :text}),
    phone: Map.new([1, 4, 6, 7, 8, 9, 10, 11, 12], &{&1, :text}),
    organisation: Map.new([1, 3, 4, 10], &{&1, :text}),
    text: Map.new(1..5, &{&1, :text})
  }

  @forms for {segment_id, fields_by_form} <- @fields,
             {form, positions} <- fields_by_form,
             position <- positions,
             into: %{},
             do: {{segment_id, position}, form}

  @doc """
  The components of a field that hold PHI values, with the kind of each fake value. A
  field that holds none has no such component.
  """
  @spec components(segment_id :: String.t(), position :: pos_integer()) ::
          %{pos_integer() => FakeValue.kind()}
  def components(segment_id, position) do
    case @forms do
      %{{^segment_id, ^position} => form} -> Map.fetch!(@components, form)
      _other_field -> %{}
    end
  end
end
