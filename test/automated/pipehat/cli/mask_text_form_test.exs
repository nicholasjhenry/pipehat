defmodule Pipehat.CLI.MaskTextFormTest do
  # FR-0025 R2
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  describe "masking message in Latin-1" do
    setup do
      control_text = <<"MSH|^~\\&|CAF", 0xC9, "||||||ADT^A01\r">>
      control_environment = Controls.CLI.Environment.holding(control_text, terminal?: false)

      result = CLI.run(["--mask", Controls.CLI.Environment.file_name()], control_environment)

      %{output: IO.iodata_to_binary(result.output), text: control_text}
    end

    test "is still in Latin-1", %{output: output, text: text} do
      assert output == text
    end
  end

  describe "masking message that declares another escape character" do
    setup do
      control_text =
        Controls.Message.segments(["MSH|^~!&|||||||ADT^A01", "PID|1||A!T!B"])

      control_environment = Controls.CLI.Environment.holding(control_text, terminal?: false)

      result = CLI.run(["--mask", Controls.CLI.Environment.file_name()], control_environment)

      %{output: IO.iodata_to_binary(result.output)}
    end

    test "keeps the escape sequence", %{output: output} do
      assert output =~ ~r/PID\|1\|\|[A-Z]!T![A-Z]\r/
    end
  end
end
