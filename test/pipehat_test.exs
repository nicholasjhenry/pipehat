defmodule PipehatTest do
  use ExUnit.Case
  doctest Pipehat

  test "greets the world" do
    assert Pipehat.hello() == :world
  end
end
