defmodule Pipehat.Controls.Comparison do
  @moduledoc """
  The canonical pair of files to compare. Each file holds an MSH segment that
  differs in its time and its control id, and then the given segments.
  """

  alias Pipehat.Controls

  def left_file_name, do: "some-left-message.hl7"
  def right_file_name, do: "some-right-message.hl7"

  @doc "An environment whose two files hold the given segments after the MSH segment."
  def environment(left_segments, right_segments) do
    files = %{
      left_file_name() => left_text(left_segments),
      right_file_name() => right_text(right_segments)
    }

    Controls.CLI.Environment.example(read_file: Controls.CLI.Environment.file_reader(files))
  end

  def left_text(segments) do
    Controls.Message.segments([
      "MSH|^~\\&|EPIC||||20261215143000||ADT^A08|MSG00001|P|2.5.1" | segments
    ])
  end

  def right_text(segments) do
    Controls.Message.segments([
      "MSH|^~\\&|EPIC||||20261216090000||ADT^A08|MSG00002|P|2.5.1" | segments
    ])
  end
end
