defmodule Pipehat.CLI.MainTest do
  # FR-0007, in a process of its own, because main/1 decides the bytes and the status
  use ExUnit.Case, async: true

  # Line feeds, MLLP framing, and a byte that is not UTF-8
  @text <<"\vMSH|^~\\&|EPIC\nPID|1||||REN", 0xC9, "\n", 0x1C, "\r">>

  @moduletag :tmp_dir

  for {condition, redirection, expected_status, expected_output} <- [
        {"file", "some-message.hl7", 0, @text},
        {"standard input", "- < some-message.hl7", 0, @text},
        {"file that does not exist", "some-missing-message.hl7", 2, ""},
        {"standard input that is a directory", "- < .", 2, ""}
      ] do
    describe "running program with #{condition}" do
      setup %{tmp_dir: tmp_dir} do
        File.write!(Path.join(tmp_dir, "some-message.hl7"), @text)

        {output, status} = run_program(unquote(redirection), tmp_dir)

        %{output: output, status: status}
      end

      test "exits with the status of the command", %{status: status} do
        expected_status = unquote(expected_status)

        assert status == expected_status
      end

      test "is the bytes of the command", %{output: output} do
        expected_output = unquote(expected_output)

        assert output == expected_output
      end
    end
  end

  defp run_program(arguments, directory) do
    code_paths =
      for path <- :code.get_path(), path = to_string(path), path =~ "_build", do: "-pa '#{path}'"

    command =
      "elixir #{Enum.join(code_paths, " ")} -e 'Pipehat.CLI.main(System.argv())' #{arguments}"

    System.cmd("sh", ["-c", "exec 2>/dev/null; " <> command], cd: directory)
  end
end
