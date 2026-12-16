defmodule Pipehat.MixProject do
  use Mix.Project

  def project do
    [
      app: :pipehat,
      version: "0.1.0",
      elixir: "~> 1.20",
      start_permanent: Mix.env() == :prod,
      test_paths: ["test/automated"],
      # No application starts with the program, because back_breeze logs to the output when it starts
      escript: [main_module: Pipehat.CLI, app: nil],
      deps: deps(),
      aliases: aliases(),
      dialyzer: [
        plt_file: {:no_warn, "plts/pipehat.plt"},
        plt_add_apps: [:ex_unit, :mix]
      ],

      # Docs
      name: "Pipehat",
      source_url: "https://github.com/nicholasjhenry/pipehat",
      docs: &docs/0,
      usage_rules: usage_rules()
    ]
  end

  def cli do
    [
      preferred_envs: [
        # Set :dialyzer to run in the same env as :precommit
        dialyzer: :test,
        precommit: :test,
        "test.watch": :test
      ]
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger]
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:breeze, "~> 0.6.0"},
      {:elixir_hl7, "~> 0.12.1"},
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false},
      {:dialyxir, "~> 1.4", only: [:dev, :test], runtime: false},
      {:ex_doc, "~> 0.40", only: [:dev], runtime: false},
      {:igniter, "~> 0.9", only: [:dev, :test]},
      {:mix_test_watch, "~> 1.0", only: [:dev, :test], runtime: false},
      {:usage_rules, "~> 1.2", only: [:dev]}
    ]
  end

  # Aliases are shortcuts or tasks specific to the current project.
  #
  # See the documentation for `Mix` for more info on aliases.
  defp aliases do
    [
      setup: ["deps.get"],
      precommit: [
        "compile --warnings-as-errors",
        "credo --strict",
        "dialyzer",
        "deps.unlock --unused",
        "format",
        "test"
      ],
      docs: ["docs --formatter html --warnings-as-errors"],
      "docs.open": &open_docs/1
    ]
  end

  defp open_docs(_) do
    System.cmd("open", ["doc/index.html"])
  end

  defp docs do
    [
      main: "readme",
      extras: ["README.md"]
    ]
  end

  defp usage_rules do
    [
      file: "AGENTS.md",
      usage_rules: [{:usage_rules, sub_rules: []}],
      skills: [
        location: ".claude/skills",
        # build skills that combine multiple usage rules
        build: []
      ]
    ]
  end
end
