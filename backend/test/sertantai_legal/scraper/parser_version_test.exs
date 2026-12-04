defmodule SertantaiLegal.Scraper.ParserVersionTest do
  use ExUnit.Case, async: true

  alias SertantaiLegal.Scraper.ParserVersion

  test "the current version is 12 hex characters" do
    assert ParserVersion.current() =~ ~r/^[0-9a-f]{12}$/
  end

  test "it covers the parse, its effect joins and territory, and the note parser" do
    files = ParserVersion.files()

    for f <- ~w(
          lib/sertantai_legal/scraper/lat_parser.ex
          lib/sertantai_legal/scraper/lat_parser/walker.ex
          lib/sertantai_legal/scraper/lat_parser/effects.ex
          lib/sertantai_legal/scraper/effect_target.ex
          lib/sertantai_legal/scraper/provision_text.ex
          lib/sertantai_legal/scraper/lat_parser/sort_key.ex
          lib/sertantai_legal/scraper/lat_staged_parser.ex
          lib/sertantai_legal/scraper/legislation_gov_uk/changes_feed.ex
          lib/sertantai_legal/scraper/lat_territory.ex
          lib/sertantai_legal/scraper/commentary_parser.ex
          lib/sertantai_legal/legal/lat/transforms.ex
        ),
        do: assert(f in files, f)

    assert Enum.all?(files, &File.exists?/1)
  end

  test "the digest depends on every file's path and content, not their order" do
    a = [{"a.ex", "x"}, {"b.ex", "y"}]
    assert ParserVersion.digest(a) == ParserVersion.digest(Enum.reverse(a))
    refute ParserVersion.digest(a) == ParserVersion.digest([{"a.ex", "x"}, {"b.ex", "z"}])
    refute ParserVersion.digest(a) == ParserVersion.digest([{"a.ex", "x"}, {"c.ex", "y"}])
  end

  describe "the dependencies (stamp reach by function, 2026-12-04)" do
    test "only sweet_xml and jason's lock entries, never the whole mix.lock" do
      refute "mix.lock" in ParserVersion.files()
      assert ParserVersion.deps() == ~w(sweet_xml jason)

      assert ParserVersion.current() ==
               SertantaiLegal.Scraper.SourceVersion.of_files(
                 ParserVersion.files(),
                 ~w(sweet_xml jason)
               )
    end

    test "moves on a sweet_xml or jason bump, not on an ash one" do
      lock = File.read!("mix.lock")
      entries = &SertantaiLegal.Scraper.SourceVersion.lock_entries(&1, ParserVersion.deps())

      bump = fn dep ->
        Regex.replace(~r/("#{dep}": \{:hex, :#{dep}, ")([^"]+)"/, lock, "\\1\\2-bumped\"")
      end

      assert entries.(bump.("ash")) == entries.(lock)
      refute entries.(bump.("sweet_xml")) == entries.(lock)
      refute entries.(bump.("jason")) == entries.(lock)
    end
  end
end
