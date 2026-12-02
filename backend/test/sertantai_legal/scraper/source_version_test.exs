defmodule SertantaiLegal.Scraper.SourceVersionTest do
  use ExUnit.Case, async: false

  alias SertantaiLegal.Scraper.SourceVersion

  @lock ~S"""
  %{
    "jason": {:hex, :jason, "1.4.5", "aaa", [:mix], [], "hexpm", "bbb"},
    "phoenix": {:hex, :phoenix, "1.8.0", "ccc", [:mix], [], "hexpm", "ddd"},
    "sweet_xml": {:hex, :sweet_xml, "0.7.5", "eee", [:mix], [], "hexpm", "fff"},
  }
  """

  test "only the named dependencies' lock entries, so another dependency's bump changes nothing" do
    entries = SourceVersion.lock_entries(@lock, ~w(sweet_xml jason))
    assert Enum.map(entries, &elem(&1, 0)) == ["mix.lock#jason", "mix.lock#sweet_xml"]

    bumped = String.replace(@lock, ~s("1.8.0"), ~s("1.8.1"))
    assert SourceVersion.lock_entries(bumped, ~w(sweet_xml jason)) == entries

    xml = String.replace(@lock, ~s("0.7.5"), ~s("0.7.6"))
    refute SourceVersion.lock_entries(xml, ~w(sweet_xml jason)) == entries
  end

  test "a file added under a pattern after compiling: not fresh, so Mix recompiles the module (#193)" do
    dir = Path.join("tmp", "source_version_#{System.unique_integer([:positive])}")
    File.mkdir_p!(SourceVersion.path(dir))
    on_exit(fn -> File.rm_rf!(SourceVersion.path(dir)) end)
    File.write!(SourceVersion.path(Path.join(dir, "a.ex")), "a")

    mod = :"Elixir.SourceVersionFresh#{System.unique_integer([:positive])}"

    Code.compile_quoted(
      quote do
        defmodule unquote(mod) do
          use SertantaiLegal.Scraper.SourceVersion, patterns: [unquote(dir) <> "/*.ex"]
        end
      end
    )

    assert mod.files() == [Path.join(dir, "a.ex")]
    assert mod.fresh?() and not mod.__mix_recompile__?()

    File.write!(SourceVersion.path(Path.join(dir, "b.ex")), "b")
    refute mod.fresh?()
    assert mod.__mix_recompile__?()
  end

  # #218 (Jason 2026-12-02): a pipeline stamp hashes the code alone, so a
  # doc, spec, type, comment or layout edit stales nothing (a type-only edit
  # in law_start.ex staled every build)
  describe "code/1: the code a file compiles, without docs, specs, types or layout" do
    @plain """
    defmodule M do
      @moduledoc "One thing."
      @type t :: integer()
      @doc "Doubles."
      @spec double(t()) :: t()
      def double(x), do: x * 2
    end
    """

    test "the same across a doc, spec, type, comment or whitespace edit" do
      edited = ~S'''
      defmodule M do
        @moduledoc """
        One thing, said at length.
        """
        @typedoc "A number."
        @type t :: number()
        # a comment
        @doc false
        @spec double(number()) :: number()
        def double(x),
          do: x * 2
      end
      '''

      assert SourceVersion.code(@plain) == SourceVersion.code(edited)

      assert SourceVersion.code(@plain) ==
               SourceVersion.code(String.replace(@plain, "\n", "\n\n"))

      one = "defmodule M do\n  @moduledoc \"A.\"\n  def f, do: 1\nend\n"

      assert SourceVersion.code(one) ==
               SourceVersion.code("defmodule M do\n  def f, do: 1\nend\n")
    end

    test "different for a body edit, or a module attribute the code reads" do
      refute SourceVersion.code(@plain) ==
               SourceVersion.code(String.replace(@plain, "x * 2", "x * 3"))

      a = "defmodule M do\n  @files ~w(a.md)\n  def files, do: @files\nend\n"
      refute SourceVersion.code(a) == SourceVersion.code(String.replace(a, "a.md", "b.md"))
    end

    test "of_files/3 with :code hashes .ex files by their code, other files by their bytes" do
      dir = Path.join("tmp", "source_version_code_#{System.unique_integer([:positive])}")
      File.mkdir_p!(SourceVersion.path(dir))
      on_exit(fn -> File.rm_rf!(SourceVersion.path(dir)) end)
      ex = Path.join(dir, "m.ex")
      md = Path.join(dir, "n.md")
      File.write!(SourceVersion.path(ex), @plain)
      File.write!(SourceVersion.path(md), "a")

      v = SourceVersion.of_files([ex, md], [], :code)
      File.write!(SourceVersion.path(ex), String.replace(@plain, "Doubles.", "Twice."))
      assert SourceVersion.of_files([ex, md], [], :code) == v

      refute SourceVersion.of_files([ex, md], [], :text) ==
               SourceVersion.of_files([ex, md], [], :code)

      File.write!(SourceVersion.path(md), "a ")
      refute SourceVersion.of_files([ex, md], [], :code) == v
    end
  end
end
