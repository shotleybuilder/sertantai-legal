defmodule SertantaiLegal.Scraper.ChangeVocabulary.Merge.OwnCommencement do
  @moduledoc """
  The law's own commencement read twice joins as one change (CV-S09 round
  3, M1): the commencement reader's record (`LAW:commencement:<target>@<date>`,
  from the law's own clause or orders) and the feed's "coming into force"
  effect by the law itself — or by the order the reader read (round 7) —
  on the same provision and day are one event.
  Kept apart, the feed's copy made the provision's start rest on the feed
  (NISR 1999/305 reg.20, SI 1992/3004 reg.22). The joined change keeps the
  reader's key; the feed's claims and key ride along (as an alias), and
  the evidence table chooses as for any merged change. Pure.
  """

  alias SertantaiLegal.Scraper.ChangeVocabulary.Change

  @doc "The changes with each feed self-commencement joined to the reader's record of it."
  @spec join([Change.t()], String.t()) :: [Change.t()]
  def join(changes, law) do
    prefix = law <> ":commencement:"

    own =
      for c <- changes,
          String.starts_with?(c.key, prefix),
          d = Change.value(c, :commencement, :date),
          d != nil,
          into: %{},
          do: {{c.target, d}, {c.key, Change.value(c, :commencement, :commenced_by)}}

    # by the law itself, or by the order the reader read (CV-S09 round 7:
    # 411 such pairs apart, ukpga 2007/19 s.2(4) by SI 2008/401)
    feed =
      for c <- changes,
          not String.starts_with?(c.key, prefix),
          Change.value(c, :feed, :operation) == :commenced,
          {key, order} <- [Map.get(own, {c.target, Change.value(c, :feed, :date)})],
          key != nil,
          Enum.any?(
            [Change.value(c, :feed, :by), Change.value(c, :feed, :commenced_by)],
            &(&1 != nil and &1 in [law, order])
          ),
          into: %{},
          do: {c.key <> "|" <> c.target, key}

    joined =
      changes
      |> Enum.filter(&Map.has_key?(feed, &1.key <> "|" <> &1.target))
      |> Enum.group_by(&{&1.target, Map.fetch!(feed, &1.key <> "|" <> &1.target)})

    changes
    |> Enum.reject(&Map.has_key?(feed, &1.key <> "|" <> &1.target))
    |> Enum.map(fn c ->
      case Map.get(joined, {c.target, c.key}) do
        nil ->
          c

        copies ->
          %{
            c
            | claims: c.claims ++ Enum.flat_map(copies, & &1.claims),
              aliases: Enum.uniq(c.aliases ++ Enum.flat_map(copies, &[&1.key | &1.aliases]))
          }
      end
    end)
  end

  @doc """
  The feed first (Waste, Water and Climate: Merge, Decision 1, Jason
  2026-11-29: "Feed date wins unless proven wrong"; RULES
  `feed-differences-are-patterns-by-feed-coverage`): on a row whose coming
  into force the feed dates, the Reader's commencement on a day the feed
  doesn't hold gives way, its key kept as an alias on the feed's earliest
  record. On a proven feed error (`errors`: the law's rows in
  `feed_errors.json`) the feed's record on a day the Reader doesn't hold
  gives way instead. A row the feed doesn't date keeps the Reader's. Run
  after `join/2`.
  """
  @spec feed_first([Change.t()], String.t(), MapSet.t()) :: [Change.t()]
  def feed_first(changes, law, errors) do
    prefix = law <> ":commencement:"

    gone =
      changes
      |> Enum.filter(&commencement?(&1, prefix))
      |> Enum.group_by(& &1.target)
      |> Enum.flat_map(fn {t, on} -> giving_way(on, prefix, MapSet.member?(errors, t)) end)
      |> Map.new()

    for c <- changes, not Map.has_key?(gone, {c.key, c.target}) do
      kept = for {{k, _}, to} <- gone, to == {c.key, c.target}, do: k
      if kept == [], do: c, else: %{c | aliases: Enum.uniq(c.aliases ++ kept)}
    end
  end

  defp commencement?(c, prefix), do: String.starts_with?(c.key, prefix) or feed_dated?(c)

  # {gone, kept} pairs on one row: the Reader's records on a day the feed
  # doesn't date (on a proven feed error, the feed's on a day the Reader
  # doesn't), each kept as an alias on the row's earliest winner
  defp giving_way(on, prefix, error?) do
    {reader, feed} = Enum.split_with(on, &String.starts_with?(&1.key, prefix))
    reader_only = Enum.reject(reader, &feed_dated?/1)
    winners = if error?, do: reader, else: Enum.filter(on, &feed_dated?/1)
    losers = if error?, do: feed, else: reader_only
    date = if error?, do: &reader_date/1, else: &feed_date/1
    loser_date = if error?, do: &feed_date/1, else: &reader_date/1
    days = MapSet.new(winners, date)

    case Enum.sort_by(winners, date, Date) do
      [] ->
        []

      [first | _] ->
        for c <- losers,
            not MapSet.member?(days, loser_date.(c)),
            do: {{c.key, c.target}, {first.key, first.target}}
    end
  end

  defp feed_dated?(c),
    do: Change.value(c, :feed, :operation) == :commenced and feed_date(c) != nil

  defp feed_date(c), do: Change.value(c, :feed, :date)
  defp reader_date(c), do: Change.value(c, :commencement, :date)
end
