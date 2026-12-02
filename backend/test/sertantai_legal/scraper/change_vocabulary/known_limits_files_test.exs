defmodule SertantaiLegal.Scraper.ChangeVocabulary.KnownLimitsFilesTest do
  @moduledoc """
  A family's known-limits list is data, found at run time (#218): registering
  one moves no stamp, so it refolds only its own laws (each law's known
  sids are its fold input), never every switched family.
  """
  use ExUnit.Case, async: true

  alias SertantaiLegal.Scraper.ChangeVocabulary.{FoldVersion, KnownLimits}
  alias SertantaiLegal.Scraper.SourceVersion

  test "the CV-06 lists, then every family's list under switch-over/" do
    assert KnownLimits.files() == [
             "data/reports/change-vocabulary/cv-06a-known-limits.md",
             "data/reports/change-vocabulary/cv-06-date-gaps.md",
             "data/reports/switch-over/environmental-protection-known-limits.md",
             "data/reports/switch-over/fire-and-ohs-known-limits.md",
             "data/reports/switch-over/maritime-safety-known-limits.md",
             "data/reports/switch-over/waste-water-and-climate-known-limits.md"
           ]
  end

  test "no list is in the fold's stamp, and the module's code (what the stamp hashes) names none" do
    refute Enum.any?(FoldVersion.files(), &String.ends_with?(&1, ".md"))

    code =
      "lib/sertantai_legal/scraper/change_vocabulary/known_limits.ex"
      |> File.read!()
      |> SourceVersion.code()

    refute code =~ "waste-water-and-climate-known-limits.md"
  end
end
