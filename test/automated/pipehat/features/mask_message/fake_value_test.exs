defmodule Pipehat.Features.MaskMessage.FakeValueTest do
  # FR-0026
  use ExUnit.Case, async: true

  alias Pipehat.Controls
  alias Pipehat.Features.MaskMessage.FakeValue

  for {kind, value} <- [
        {:text, "12345"},
        {:text, "12 Main St. Apt-4b"},
        {:family_name, "DOE"},
        {:given_name, "Jane"},
        {:date, "19800101"}
      ] do
    describe "computing fake of #{kind} #{value}" do
      setup do
        control_masking_key = Controls.MaskingKey.example()

        fake_value = FakeValue.compute(unquote(value), unquote(kind), control_masking_key)

        %{fake_value: fake_value, masking_key: control_masking_key}
      end

      test "is the same given same masking key", %{
        fake_value: fake_value,
        masking_key: masking_key
      } do
        repeated_fake_value = FakeValue.compute(unquote(value), unquote(kind), masking_key)

        assert fake_value == repeated_fake_value
      end

      test "is another given other masking key", %{fake_value: fake_value} do
        other_masking_key = Controls.MaskingKey.Other.example()
        other_fake_value = FakeValue.compute(unquote(value), unquote(kind), other_masking_key)

        refute fake_value == other_fake_value
      end
    end
  end

  for {value, kind, expected_form} <- [
        {"12345", :text, ~S"\A\d{5}\z"},
        {"12 Main St. Apt-4b", :text,
         ~S"\A\d{2} [A-Z][a-z]{3} [A-Z][a-z]\. [A-Z][a-z]{2}-\d[a-z]\z"},
        {"Éric", :text, ~S"\A[A-Z][a-z]{3}\z"},
        {~S"A\T\B", :text, ~S"\A[A-Z]\\T\\[A-Z]\z"},
        {"DOE", :family_name, ~S"\A[A-Z]{3,}\z"},
        {"Doe", :family_name, ~S"\A[A-Z][a-z]{2,}\z"},
        {"JANE", :given_name, ~S"\A[A-Z]{3,}\z"},
        {"Q", :given_name, ~S"\A[A-Z]\z"},
        {"1980", :date, ~S"\A\d{4}\z"},
        {"198001", :date, ~S"\A\d{4}(0[1-9]|1[0-2])\z"},
        {"19800101", :date, ~S"\A\d{4}(0[1-9]|1[0-2])(0[1-9]|1\d|2[0-8])\z"},
        {"19800101143000.25-0500", :date, ~S"\A\d{8}000000\.00-0000\z"},
        {"\\T\\", :text, ~S(\A\\T\\\z)},
        {"19800101 (per mother ANN, MRN 555)", :date,
         ~S"\A\d{8} \([a-z]{3} [a-z]{6} [A-Z]{3}, [A-Z]{3} \d{3}\)\z"},
        {"19700202T JANE", :date, ~S"\A\d{8}[A-Z] [A-Z]{4}\z"},
        {"\u06001", :text, ~S"\A\x{0600}\d\z"},
        {"E\u0301", :text, ~S"\A[A-Z]\z"},
        {"12\\.br\\MAIN", :text, ~S"\A\d\d\\\.br\\[A-Z]{4}\z"},
        {"A\\X4A4F45\\B", :text, ~S"\A[A-Z]{2}\z"},
        {"\"\"", :text, ~S(\A""\z)},
        {"\"\"", :family_name, ~S(\A""\z)},
        {"\"\"", :date, ~S(\A""\z)}
      ] do
    describe "computing fake of #{kind} with form of #{value}" do
      setup do
        control_masking_key = Controls.MaskingKey.example()

        fake_value = FakeValue.compute(unquote(value), unquote(kind), control_masking_key)

        %{fake_value: fake_value}
      end

      test "keeps the form", %{fake_value: fake_value} do
        assert fake_value =~ Regex.compile!(unquote(expected_form), "u")
      end
    end
  end

  describe "computing fakes of date that keep what surrounds it" do
    setup do
      control_masking_key = Controls.MaskingKey.example()

      fake_value = FakeValue.compute("19700202T JANE", :date, control_masking_key)

      %{fake_value: fake_value}
    end

    test "replaces the words", %{fake_value: fake_value} do
      refute fake_value =~ "JANE"
    end
  end

  describe "computing fakes of one value as two kinds" do
    setup do
      control_masking_key = Controls.MaskingKey.example()

      fake_values =
        Enum.map([:text, :date], &FakeValue.compute("19800101", &1, control_masking_key))

      %{fake_values: fake_values}
    end

    test "is a fake for each kind", %{fake_values: [fake_text, fake_date]} do
      refute fake_text == fake_date
    end
  end

  describe "computing fakes of shortest values" do
    setup do
      control_masking_key = Controls.MaskingKey.example()
      characters = Enum.map(Enum.concat([?0..?9, ?A..?Z, ?a..?z]), &<<&1>>)

      kept = Enum.filter(characters, &(FakeValue.compute(&1, :text, control_masking_key) == &1))

      %{kept: kept}
    end

    test "keeps no value", %{kept: kept} do
      expected_kept = []

      assert kept == expected_kept
    end
  end

  describe "computing fakes of names that are in the lists" do
    setup do
      # One key does not meet each name in each spelling, so the test takes several
      control_masking_keys = for number <- 1..5, do: "#{Controls.MaskingKey.example()}-#{number}"

      kept =
        for masking_key <- control_masking_keys,
            {kind, names} <- FakeValue.names(),
            name <- names,
            spelling <- [name, String.upcase(name), String.downcase(name)],
            fake_name = FakeValue.compute(spelling, kind, masking_key),
            String.upcase(fake_name) == String.upcase(name),
            do: name

      %{kept: kept}
    end

    test "keeps no name", %{kept: kept} do
      expected_kept = []

      assert kept == expected_kept
    end
  end

  describe "computing fakes of one value in two cases" do
    setup do
      control_masking_key = Controls.MaskingKey.example()

      fake_values =
        Enum.map(["DOE", "Doe"], &FakeValue.compute(&1, :family_name, control_masking_key))

      %{fake_names: Enum.map(fake_values, &String.upcase/1)}
    end

    test "is the same name", %{fake_names: [upper_case_name, mixed_case_name]} do
      assert upper_case_name == mixed_case_name
    end
  end
end
