defmodule Pipehat.Features.BrowseMessage.View do
  @moduledoc """
  The Breeze view of the browser. It passes each key to the state, and draws the lines
  of the screen.
  """

  use Breeze.View

  alias Pipehat.Features.BrowseMessage.Browser
  alias Pipehat.Features.BrowseMessage.Screen

  @doc "Opens the browser on the terminal, and returns when the user closes it."
  @spec open(Browser.t()) :: :ok | {:error, term()}
  def open(browser) do
    # back_breeze writes a warning to the terminal where no limit is set
    Application.put_env(:back_breeze, :render_cache_max_memory_bytes, 64 * 1024 * 1024)

    with {:ok, _applications} <- Application.ensure_all_started(:breeze) do
      :logger.set_primary_config(:level, :none)
      # The command line sets the terminal to bytes, and the browser draws characters
      :io.setopts(:standard_io, encoding: :unicode)

      Breeze.Server.run(view: __MODULE__, start_opts: [browser: browser])
    end
  end

  @impl true
  def mount(options, term), do: {:ok, assign(term, browser: Keyword.fetch!(options, :browser))}

  @impl true
  def render(assigns) do
    ~H"""
    <box class="w-screen h-screen">
      <box
        :for={line <- Screen.lines(@browser, @breeze.terminal.width, @breeze.terminal.height)}
        class="h-1 overflow-hidden"
      >
        {line}
      </box>
    </box>
    """
  end

  @impl true
  def handle_event(:input, %{"key" => "q"}, term), do: {:stop, term}
  def handle_event(_event, _payload, term), do: {:noreply, term}
end
