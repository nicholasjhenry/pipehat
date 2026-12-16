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

      # Ctrl+C would stop the Erlang system at once, and leave the terminal as the browser
      # drew it. It now comes as a key. Raw mode starts first, because it sets the terminal
      # again, and Breeze leaves it as it is where it is on.
      :shell.start_interactive({:noshell, :raw})
      set_terminal("-isig")

      try do
        Breeze.Server.run(view: __MODULE__, start_opts: [browser: browser])
      after
        set_terminal("isig")
      end
    end
  end

  # A process that Erlang starts has no terminal of its own, so stty takes it by its name
  defp set_terminal(setting) do
    System.cmd("sh", [
      "-c",
      ~s[stty "$0" < "/dev/$(ps -o tty= -p "$1" | tr -d ' ')" 2> /dev/null],
      setting,
      System.pid()
    ])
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
  def handle_event(:input, %{"key" => "c", "ctrlKey" => true}, term), do: {:stop, term}
  def handle_event(:input, %{"key" => "q"}, term), do: {:stop, term}

  def handle_event(:input, %{"key" => key}, term),
    do: {:noreply, assign(term, browser: press(term.assigns.browser, key))}

  def handle_event(_event, _payload, term), do: {:noreply, term}

  defp press(browser, "ArrowDown"), do: Browser.move_to_segment(browser, :next)
  defp press(browser, "ArrowUp"), do: Browser.move_to_segment(browser, :previous)
  defp press(browser, "ArrowRight"), do: Browser.move_to_field(browser, :next)
  defp press(browser, "ArrowLeft"), do: Browser.move_to_field(browser, :previous)
  defp press(browser, _key), do: browser
end
