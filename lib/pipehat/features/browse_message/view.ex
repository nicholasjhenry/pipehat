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
  def mount(options, term) do
    {:ok,
     assign(term,
       browser: Keyword.fetch!(options, :browser),
       copy: Keyword.get(options, :copy, &copy/1)
     )}
  end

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

  def handle_event(:input, %{"key" => key} = event, term) do
    browser = Browser.clear_notice(term.assigns.browser)
    control? = event["ctrlKey"] == true

    case {browser.state, key} do
      # A letter with the control key is no text. Some terminals send Backspace with it.
      {_state, key} when control? and key != "Backspace" -> {:noreply, term}
      {:browsing, "q"} -> {:stop, term}
      {:browsing, "y"} -> {:noreply, assign(term, browser: copy_path(browser, term.assigns.copy))}
      {:browsing, key} -> {:noreply, assign(term, browser: press(browser, key))}
      {_searching, key} -> {:noreply, assign(term, browser: press_in_search(browser, key))}
    end
  end

  def handle_event(_event, _payload, term), do: {:noreply, term}

  defp copy_path(browser, copy) do
    copy.(browser.cursor.path)

    Browser.notify(browser, "sent #{browser.cursor.path} to the clipboard")
  end

  # The escape sequence OSC 52 asks the terminal to fill the clipboard
  defp copy(text), do: IO.write("\e]52;c;#{Base.encode64(text)}\e\\")

  defp press(browser, "ArrowDown"), do: Browser.move_to_segment(browser, :next)
  defp press(browser, "ArrowUp"), do: Browser.move_to_segment(browser, :previous)
  defp press(browser, "ArrowRight"), do: Browser.move_to_field(browser, :next)
  defp press(browser, "ArrowLeft"), do: Browser.move_to_field(browser, :previous)
  defp press(browser, "/"), do: Browser.start_search(browser)
  defp press(browser, "n"), do: Browser.repeat_search(browser)
  defp press(browser, _key), do: browser

  defp press_in_search(browser, "Enter"), do: Browser.finish_search(browser)
  defp press_in_search(browser, "Escape"), do: Browser.cancel_search(browser)
  # A terminal sends the one or the other for the Backspace key
  defp press_in_search(browser, key) when key in ["Backspace", "\d"], do: Browser.erase(browser)

  defp press_in_search(browser, key) do
    # Any other key with a name, such as ArrowUp, is longer than one character
    if String.length(key) == 1, do: Browser.type(browser, key), else: browser
  end
end
