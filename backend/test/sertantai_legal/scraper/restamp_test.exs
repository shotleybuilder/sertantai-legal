defmodule SertantaiLegal.Scraper.RestampTest do
  @moduledoc "The stored stamps' translation (stamp reach by function, 2026-12-04): pure plans, and the git reads."
  use ExUnit.Case, async: true

  alias SertantaiLegal.Scraper.{Restamp, SourceVersion}
  alias SertantaiLegal.Scraper.Restamp.Git

  defp reader(map), do: &Map.get(map, &1)

  @lock ~s(%{\n  "ash": {:hex, :ash, "3.0.0"},\n  "jason": {:hex, :jason, "1.4.0"},\n}\n)
  @a "defmodule A do\n  def f, do: 1\nend\n"
  @a_doc "defmodule A do\n  @doc \"f\"\n  # a comment\n  def f, do: 1\nend\n"
  @a_code "defmodule A do\n  def f, do: 2\nend\n"
  @stamp "defmodule S do\n  use X, hash: :code\nend\n"
  @stamp_moved "defmodule S do\n  use X, hash: :reach, entries: ~w(a.ex)\nend\n"

  describe "code_digest/3" do
    test "is what SourceVersion.of_files/3 gives on disk" do
      files =
        ~w(lib/sertantai_legal/scraper/source_version.ex lib/sertantai_legal/scraper/source_version/reach.ex)

      assert Restamp.code_digest(files, ~w(jason), Git.disk()) ==
               SourceVersion.of_files(files, ~w(jason), :code)
    end

    test "is nil when a file is missing" do
      assert Restamp.code_digest(["a.ex"], [], reader(%{})) == nil
    end
  end

  describe "pipeline_plan/4" do
    setup do
      base = reader(%{"a.ex" => @a, "s.ex" => @stamp, "mix.lock" => @lock})
      %{base: base, old: Restamp.code_digest(~w(a.ex s.ex), ~w(jason), base)}
    end

    test "translates the base value when only docs, comments and the stamps' own files moved",
         c do
      now = reader(%{"a.ex" => @a_doc, "s.ex" => @stamp_moved, "mix.lock" => @lock})

      assert Restamp.pipeline_plan({~w(a.ex s.ex), ~w(jason)}, ["s.ex"], {c.base, now}, "new") ==
               {:ok, %{c.old => "new"}}
    end

    test "translates nothing when a listed file's code moved", c do
      now = reader(%{"a.ex" => @a_code, "s.ex" => @stamp, "mix.lock" => @lock})

      assert Restamp.pipeline_plan({~w(a.ex s.ex), ~w(jason)}, ["s.ex"], {c.base, now}, "new") ==
               {:changed, ["a.ex"]}
    end

    test "translates nothing when a named dep's lock entry moved, but not for another dep", c do
      bumped = String.replace(@lock, "1.4.0", "1.4.1")
      ash = String.replace(@lock, "3.0.0", "3.1.0")
      files = {~w(a.ex s.ex), ~w(jason)}

      assert {:changed, ["mix.lock"]} =
               Restamp.pipeline_plan(
                 files,
                 ["s.ex"],
                 {c.base, reader(%{"a.ex" => @a, "s.ex" => @stamp, "mix.lock" => bumped})},
                 "new"
               )

      assert {:ok, _} =
               Restamp.pipeline_plan(
                 files,
                 ["s.ex"],
                 {c.base, reader(%{"a.ex" => @a, "s.ex" => @stamp, "mix.lock" => ash})},
                 "new"
               )
    end
  end

  describe "pipeline_plan/5 by text (a stamp listing the stamps' own files, LabelVersion)" do
    test "translates when only the stamps' own files moved, not when another file's text did" do
      base = reader(%{"a.ex" => @a, "s.ex" => @stamp})
      old = Restamp.text_digest(~w(a.ex s.ex), [], base)
      own_moved = reader(%{"a.ex" => @a, "s.ex" => @stamp_moved})
      comment = reader(%{"a.ex" => @a_doc, "s.ex" => @stamp})

      assert Restamp.pipeline_plan({~w(a.ex s.ex), []}, ["s.ex"], {base, own_moved}, "new", :text) ==
               {:ok, %{old => "new"}}

      assert Restamp.pipeline_plan({~w(a.ex s.ex), []}, ["s.ex"], {base, comment}, "new", :text) ==
               {:changed, ["a.ex"]}
    end
  end

  describe "parser_plan/2" do
    test "an old value whose every revision gives today's new value is translated" do
      assert Restamp.parser_plan([{"o1", "n"}, {"o1", "n"}, {"o2", "n"}], "n") == %{
               "o1" => "n",
               "o2" => "n"
             }
    end

    test "an old value from code unlike today's stays, and so does one revisions disagree on" do
      assert Restamp.parser_plan(
               [{"o1", "x"}, {"o2", "n"}, {"o2", "x"}, {nil, "n"}, {"o3", nil}],
               "n"
             ) == %{}
    end
  end

  test "patterns/1 reads either form" do
    assert Restamp.patterns("use X,\n patterns: ~w(\n a.ex\n b/*.ex\n mix.lock\n )") ==
             ~w(a.ex b/*.ex mix.lock)

    assert Restamp.patterns("@patterns ~w(a.ex)\n use X, patterns: @patterns") == ~w(a.ex)
    assert Restamp.patterns("defmodule A do end") == []
  end

  test "glob/1 matches within one path segment" do
    m = Restamp.glob("lib/p/*.ex")
    assert m.("lib/p/a.ex")
    refute m.("lib/p/q/a.ex")
    refute m.("lib/p/a.exs")
  end

  @tag :tmp_dir
  test "Git reads files and revisions at a revision", %{tmp_dir: dir} do
    git = fn args -> {_, 0} = System.cmd("git", args, cd: dir, stderr_to_stdout: true) end
    git.(["init", "-q"])
    git.(["config", "user.email", "t@t"])
    git.(["config", "user.name", "t"])
    File.mkdir_p!(Path.join(dir, "backend/lib"))
    File.write!(Path.join(dir, "backend/lib/a.ex"), "one")
    git.(["add", "."])
    git.(["commit", "-qm", "one"])
    File.write!(Path.join(dir, "backend/lib/a.ex"), "two")
    File.write!(Path.join(dir, "backend/lib/b.ex"), "b")
    git.(["add", "."])
    git.(["commit", "-qm", "two"])

    [r1, r2] = Git.revisions(["lib/a.ex"], "2000-01-01", dir)
    assert Git.reader(r1, dir).("lib/a.ex") == "one"
    assert Git.reader(r2, dir).("lib/a.ex") == "two"
    assert Git.reader(r1, dir).("lib/b.ex") == nil
    assert Git.files(r1, dir) == ["lib/a.ex"]
    assert Git.files(r2, dir) == ["lib/a.ex", "lib/b.ex"]
  end

  @tag :tmp_dir
  test "a JSON cache store counts and rewrites one value, leaving the rest", %{tmp_dir: dir} do
    alias SertantaiLegal.Scraper.Restamp.Stores
    File.write!(Path.join(dir, "a.json"), Jason.encode!(%{"reader" => "old", "x" => 1}))
    File.write!(Path.join(dir, "b.json"), Jason.encode!(%{"reader" => "other"}))
    store = {:json_dir, dir, "reader"}

    assert Stores.values(store) == %{"old" => 1, "other" => 1}
    assert Stores.rewrite(store, "old", "new") == 1
    assert Stores.values(store) == %{"new" => 1, "other" => 1}
    assert Jason.decode!(File.read!(Path.join(dir, "a.json"))) == %{"reader" => "new", "x" => 1}
  end
end
