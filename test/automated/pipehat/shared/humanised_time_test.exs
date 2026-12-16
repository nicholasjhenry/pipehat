defmodule Pipehat.Shared.HumanisedTimeTest do
  # FR-0006 R1 to R3
  use ExUnit.Case, async: true

  alias Pipehat.Shared.HumanisedTime

  for {text, kind, expected_time} <- [
        {"2026", :timestamp, "2026"},
        {"202612", :timestamp, "2026-12"},
        {"20261215", :timestamp, "2026-12-15"},
        {"2026121514", :timestamp, "2026-12-15 14h"},
        {"202612151430", :timestamp, "2026-12-15 14:30"},
        {"20261215143000", :timestamp, "2026-12-15 14:30"},
        {"20261215143005", :timestamp, "2026-12-15 14:30:05"},
        {"20261215143000.25", :timestamp, "2026-12-15 14:30:00.25"},
        {"20261215143000-0500", :timestamp, "2026-12-15 14:30 -05:00"},
        {"20261215+0100", :timestamp, "2026-12-15 +01:00"},
        {"1430", :time, "14:30"},
        {"14", :time, "14h"},
        {"20261215143000+9999", :timestamp, nil},
        {"20261215143000+0160", :timestamp, nil},
        {"143005+0100", :time, "14:30:05 +01:00"},
        {"20261315", :timestamp, nil},
        {"20260230", :timestamp, nil},
        {"202612152560", :timestamp, nil},
        {"2026-12-15", :timestamp, nil},
        {"20261", :timestamp, nil},
        {"tomorrow", :timestamp, nil},
        {"", :timestamp, nil},
        {"2575", :time, nil}
      ] do
    describe "humanising #{kind} #{text}" do
      setup do
        %{time: HumanisedTime.format(unquote(text), unquote(kind))}
      end

      test "is the form that a person reads", %{time: time} do
        expected_time = unquote(expected_time)

        assert time == expected_time
      end
    end
  end
end
