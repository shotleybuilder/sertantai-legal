defmodule SertantaiLegal.Scraper.ChangeVocabulary.Conflicts do
  @moduledoc """
  Where the law's text and legislation.gov.uk disagree inside one change
  (source authority, Jason 2026-10-21: "primary wins, conflicts reported"):
  a primary value and a derived claim on the same attribute that differ
  (`values/1`), reported whichever side wins. Like for like only
  (`like_for_like?/5`, which `Evidence` also overrides by): the markup
  shows a substitution as an insertion (`@agree`), the law commencing a
  change is not the law making it (`commenced_by` apart), words the law's
  text changes in a provision are a whole provision where the change sits
  below it (`:placed`), the feed's level speaks only for the provision it
  names, its "in part" is words omitted or a repeal for a territory, and
  its first stage, with its commencing law, is not the completing date.
  Derived on read, never stored (CV-04). A law's report of every kind is
  `Conflicts.Report`'s. Value conflicts compare the law's text with
  legislation.gov.uk's markup and feed only, not with our own inference
  of an affecting law's territory (`:law`). Pure.
  """

  alias SertantaiLegal.Scraper.ChangeVocabulary.{Change, Evidence}
  alias SertantaiLegal.Scraper.LatRef

  @type value_conflict :: {atom(), {atom(), term()}, {atom(), term()}}

  # a primary value and the markup's that say the same thing: its Addition
  # marks a substitution's new words (CV-S08). The feed's "inserted" against
  # the law's "substituted" is a disagreement: a quote's new number (asp
  # 2002/3 s.29C; Waste, Water and Climate: Evidence, Decision 1)
  @agree [{:markup, :operation, :substituted, :inserted}]

  # the derived sources that are legislation.gov.uk's
  @legislation_gov_uk [:markup, :feed]

  @doc "The change's primary values each derived claim on the same attribute contradicts."
  @spec values(Change.t()) :: [value_conflict()]
  def values(%Change{resolved: nil}), do: []

  def values(%Change{resolved: r} = c) do
    # from the list, not the tiers map: a map's atom keys iterate in
    # atom-table order, which moves between VMs (Maritime Safety: Store and
    # build, 2026-11-06)
    derived = for s <- @legislation_gov_uk, Evidence.tier(s) == :derived, do: s

    own =
      for {attribute, source} <- Enum.sort(r.sources),
          Evidence.tier(source) == :primary,
          value = Map.get(r, attribute),
          s <- derived,
          other <- Change.values(c, s, attribute),
          disagree?(c, s, attribute, value, other),
          do: {attribute, {source, value}, {s, other}}

    own ++ overridden(c, r)
  end

  # legislation.gov.uk's value taken over the law's (`Evidence` overrides,
  # Waste, Water and Climate: Evidence): the law's differing claim is still
  # reported, primary first
  defp overridden(c, r) do
    for {attribute, source} <- Enum.sort(r.sources),
        source in @legislation_gov_uk,
        value = Map.get(r, attribute),
        primary <- [:law_text, :commencement],
        own <- Change.values(c, primary, attribute),
        disagree?(c, source, attribute, own, value),
        uniq: true,
        do: {attribute, {primary, own}, {source, value}}
  end

  defp disagree?(c, s, attribute, value, other),
    do:
      other != value and {s, attribute, value, other} not in @agree and
        not placed_above?(c, attribute, value, other) and
        like_for_like?(c, s, attribute, value, other)

  # like for like (CV-S08 round 1): the feed's level speaks only for the
  # provision it placed the event on (its "words" on s.11(4)(b) is no claim
  # on the new s.11(4)(i)); its "in part" is the law's words omitted; its
  # first stage ("for specified purposes") is not the date the law brings
  # the change fully into force — the feed's own completing date is
  @doc """
  True when legislation.gov.uk's `other` (from source `s`) is a claim on
  the same thing as the law's `value` (like for like, CV-S08 round 1):
  what `Evidence` overrides on, and what is reported as a conflict.
  """
  @spec like_for_like?(Change.t(), atom(), atom(), term(), term()) :: boolean()
  def like_for_like?(c, s, attribute, value, other), do: like?(c, s, attribute, value, other)

  defp like?(c, :feed, :level, :words, :provision),
    do: Evidence.placed_here?(c) and Change.value(c, :feed, :operation) != :repealed_in_part

  defp like?(c, :feed, :level, _value, _other), do: Evidence.placed_here?(c)

  # legacy markup (d29p…, M_F_…) wraps text under a note whatever the
  # change (round 4: an Addition round a provision repealed but still
  # shown, HSWA s.84(5)): its operation fills a gap, never contradicts
  defp like?(c, :markup, :operation, _value, other),
    do:
      Enum.any?(
        c.claims,
        &(&1.source == :markup and &1.attribute == :operation and &1.value == other and
            not legacy?(&1.ref))
      )

  # the law's "words repealed", or its repeal confined to a territory, is
  # the feed's "repealed in part" (WRA 1991 s.17(4); Coronavirus Act 2020
  # s.78 by its s.89(1), E+W+S: Waste, Water and Climate: Evidence, golden)
  defp like?(c, _s, :operation, :repealed, :repealed_in_part),
    do:
      Change.value(c, :law_text, :level) != :words and
        Change.value(c, :law_text, :territory) == nil

  # (an earlier stage the feed marks partial — its completion a record of
  # its own, HSWA s.47(7) — is no claim on the full date either)
  defp like?(c, :feed, :date, value, other),
    do:
      value not in Change.values(c, :feed, :date_full) and
        not (Change.value(c, :feed, :partial) == true and is_struct(value, Date) and
               is_struct(other, Date) and Date.compare(other, value) == :lt)

  # nor is its commencing law: the earlier stage's, not the full date's (WIA
  # 1991 s.33A by 2014 c.21; Waste, Water and Climate: Evidence, Decision 5)
  defp like?(c, :feed, :commenced_by, _value, _other), do: not earlier_stage?(c)

  defp like?(_c, _s, _attribute, _value, _other), do: true

  defp earlier_stage?(%Change{resolved: %{date: %Date{} = date}} = c) do
    feed = Change.value(c, :feed, :date)

    Change.value(c, :feed, :partial) == true and is_struct(feed, Date) and
      Date.compare(feed, date) == :lt
  end

  defp earlier_stage?(_c), do: false

  defp legacy?(ref) when is_binary(ref), do: ref =~ ~r/^(?:d\d+p\d+|M_F_|V_NI_)/
  defp legacy?(_ref), do: false

  # the law's text named a provision above where the change sits: its
  # words there are a whole provision here
  defp placed_above?(c, :level, :words, :provision) do
    case Change.value(c, :law_text, :placed) do
      nil -> false
      placed -> placed in tl(LatRef.ancestors(c.target))
    end
  end

  defp placed_above?(_c, _attribute, _value, _other), do: false
end
