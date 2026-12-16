defmodule Pipehat.Controls.MaskingKey do
  @moduledoc "The canonical masking key, and another one."

  def example, do: "some-masking-key-of-32-characters"

  defmodule Other do
    @moduledoc "A masking key that is not the canonical one."

    def example, do: "some-other-masking-key-of-38-characters"
  end

  defmodule Short do
    @moduledoc "A masking key with one character less than the minimum."

    def example, do: "15-characters-x"
  end
end
