defmodule SertantaiLegal.Scraper.LatReparseTest do
  use SertantaiLegal.DataCase

  alias SertantaiLegal.Legal.LegalRegister
  alias SertantaiLegal.Repo
  alias SertantaiLegal.Scraper.{LatPersister, LatReparse}

  defp row(name, n, text) do
    %{
      section_id: "#{name}:reg.#{n}",
      law_name: name,
      section_type: "article",
      part: nil,
      chapter: nil,
      heading_group: nil,
      schedule: nil,
      provision: "#{n}",
      sub: nil,
      paragraph: nil,
      sub_paragraph: nil,
      extent_code: nil,
      sort_key: "000.000.000~",
      position: n,
      depth: 1,
      hierarchy_path: "provision.#{n}",
      text: text,
      amendment_count: nil,
      modification_count: nil,
      commencement_count: nil,
      extent_count: nil
    }
  end

  defp law do
    name = "UK_uksi_2099_#{System.unique_integer([:positive])}"

    law =
      LegalRegister
      |> Ash.Changeset.for_create(:create, %{
        country: "uk",
        name: name,
        title_en: "Test Regulations",
        type_code: "uksi",
        year: 2099,
        number: "1"
      })
      |> Ash.create!()

    # Older-format keys (3 segments), enriched.
    {:ok, _} = LatPersister.persist([row(name, 1, "One."), row(name, 2, "Two.")], name, law.id)

    Repo.query!(
      "UPDATE legal_articles SET drrp_types = '{Duty}', taxa_enriched_at = now() WHERE law_name = $1",
      [name]
    )

    {name, law.id}
  end

  # Stands in for LatStagedParser.parse/2: re-persists with fixed rows.
  defp parse_fn(rows_for) do
    fn name ->
      {:ok, id} = Ecto.UUID.cast(law_id(name))

      case LatPersister.persist(rows_for.(name), name, id) do
        {:ok, stats} -> {:ok, %{has_errors: false, lat: stats}}
        {:error, reason} -> {:ok, %{has_errors: true, lat: %{error: reason}, error: reason}}
      end
    end
  end

  defp law_id(name) do
    %{rows: [[id]]} = Repo.query!("SELECT id::text FROM legal_register WHERE name = $1", [name])
    id
  end

  test "an empty drrp_types is not enrichment (#186)" do
    {a, _} = law()

    Repo.query!(
      "UPDATE legal_articles SET drrp_types = '{}', taxa_enriched_at = NULL WHERE law_name = $1",
      [a]
    )

    report =
      LatReparse.run([a],
        restore: "test_#{System.unique_integer([:positive])}",
        parse_fn: parse_fn(fn n -> [row(n, 1, "One."), row(n, 2, "Two.")] end)
      )

    assert %{status: :ok, laws: [%{enriched_before: 0, enriched_after: 0}]} = report
  end

  test "older_format_laws/0 finds laws whose stored sort_keys are not current-format" do
    {name, _} = law()
    assert name in LatReparse.older_format_laws()
  end

  # code review, Round 4: Making laws: a tag names one restore copy
  test "a tag already used stops the run before any write, naming the tag" do
    {a, _} = law()
    tag = "test_#{System.unique_integer([:positive])}"
    parse = parse_fn(fn n -> [row(n, 1, "One."), row(n, 2, "Two.")] end)
    assert %{status: :ok} = LatReparse.run([a], restore: tag, parse_fn: parse)

    assert_raise ArgumentError, ~r/reparse_#{tag}.*already used/, fn ->
      LatReparse.run([a], restore: tag, parse_fn: parse)
    end
  end

  test "copies the batch into the restore schema, re-parses, and reports enrichment kept" do
    {a, _} = law()
    {b, _} = law()
    tag = "test_#{System.unique_integer([:positive])}"

    report =
      LatReparse.run([a, b],
        restore: tag,
        parse_fn: parse_fn(fn n -> [row(n, 1, "One."), row(n, 2, "Two.")] end)
      )

    assert %{status: :ok, laws: [ra, rb]} = report
    assert ra.law_name == a and rb.law_name == b
    assert ra.enriched_before == 2 and ra.enriched_after == 2
    assert ra.carried == 2

    # #189: the rollback copy is in `restore`, never `public`
    articles = "restore.reparse_#{tag}__legal_articles"
    mappings = "restore.reparse_#{tag}__control_mappings"
    assert report.restore == [articles, mappings]
    assert %{rows: [[4]]} = Repo.query!("SELECT count(*) FROM #{articles}", [])
    assert %{rows: [[0]]} = Repo.query!("SELECT count(*) FROM #{mappings}", [])
    assert public_tables(tag) == []

    assert %{rows: [[2]]} =
             Repo.query!("SELECT count(*) FROM restore.points WHERE tag = $1", ["reparse_" <> tag])
  end

  test "a batch with no rows makes no copy (#189)" do
    name = "UK_uksi_2099_#{System.unique_integer([:positive])}"

    LegalRegister
    |> Ash.Changeset.for_create(:create, %{
      country: "uk",
      name: name,
      title_en: "Test Regulations",
      type_code: "uksi",
      year: 2099,
      number: "1"
    })
    |> Ash.create!()

    tag = "test_#{System.unique_integer([:positive])}"
    report = LatReparse.run([name], restore: tag, parse_fn: parse_fn(fn _ -> [] end))

    assert report.restore == nil
    assert public_tables(tag) == []

    assert %{rows: [[0]]} =
             Repo.query!("SELECT count(*) FROM pg_tables WHERE tablename LIKE $1", ["%#{tag}%"])
  end

  defp public_tables(tag) do
    %{rows: rows} =
      Repo.query!(
        "SELECT tablename FROM pg_tables WHERE schemaname = 'public' AND tablename LIKE $1",
        ["%#{tag}%"]
      )

    rows
  end

  test "stops at the first failing law and leaves the rest untouched" do
    {a, _} = law()
    {b, _} = law()

    # Duplicated text under new ids: ambiguous, enriched → persister gate refuses.
    bad = fn n -> [row(n, 7, "Dup."), row(n, 8, "Dup."), row(n, 9, "Dup.")] end
    Repo.query!("UPDATE legal_articles SET text = 'Dup.' WHERE law_name = $1", [a])

    report =
      LatReparse.run([a, b],
        restore: "test_#{System.unique_integer([:positive])}",
        parse_fn: parse_fn(bad)
      )

    assert %{status: {:stopped, ^a}, laws: [ra]} = report
    assert ra.error =~ "gate"
    assert ra.enriched_after == 2
  end

  test "a law with no XML body (queued to the PDF backlog) is recorded and the run continues" do
    {a, _} = law()
    {b, _} = law()

    parse_fn = fn
      ^a ->
        {:ok,
         %{
           has_errors: true,
           lat: %{},
           error: "parse_lat: no XML body; 1 PDF(s) queued to backlog"
         }}

      _ ->
        {:ok, %{has_errors: false, lat: %{carried: 2}}}
    end

    report =
      LatReparse.run([a, b],
        restore: "test_#{System.unique_integer([:positive])}",
        parse_fn: parse_fn
      )

    assert %{status: :ok, laws: [ra, rb]} = report
    assert ra.error =~ "no XML body"
    assert rb.error == nil
  end

  describe "workers (LR-38)" do
    test "laws run in parallel; reports come back in input order" do
      laws = for _ <- 1..4, do: elem(law(), 0)

      report =
        LatReparse.run(laws,
          restore: "test_#{System.unique_integer([:positive])}",
          parse_fn: parse_fn(fn n -> [row(n, 1, "One."), row(n, 2, "Two.")] end),
          workers: 3
        )

      assert %{status: :ok, skipped: []} = report
      assert Enum.map(report.laws, & &1.law_name) == laws
      assert Enum.all?(report.laws, &(&1.enriched_after == 2 and &1.error == nil))
    end

    test "the first failure stops new laws starting; the rest are reported skipped" do
      laws = for _ <- 1..6, do: elem(law(), 0)
      [first | rest] = laws
      me = self()

      parse_fn = fn
        ^first ->
          {:ok, %{has_errors: true, lat: %{}, error: "enrichment gate refused"}}

        law ->
          send(me, {:parsed, law})
          Process.sleep(50)
          {:ok, %{has_errors: false, lat: %{carried: 2}}}
      end

      report =
        LatReparse.run(laws,
          restore: "test_#{System.unique_integer([:positive])}",
          parse_fn: parse_fn,
          workers: 2
        )

      assert report.status == {:stopped, first}

      parsed =
        for l <- rest,
            (receive do
               {:parsed, ^l} -> true
             after
               0 -> false
             end),
            do: l

      # only laws already in flight finished; none started after the failure
      assert length(parsed) <= 1
      assert Enum.sort(report.skipped ++ parsed) == Enum.sort(rest)
      assert Enum.map(report.laws, & &1.law_name) == [first | parsed]
    end

    test "a law that raises is its own error and stops the run" do
      [a, b] = for _ <- 1..2, do: elem(law(), 0)

      parse_fn = fn
        ^a -> raise "boom"
        _ -> {:ok, %{has_errors: false, lat: %{}}}
      end

      report =
        LatReparse.run([a, b],
          restore: "test_#{System.unique_integer([:positive])}",
          parse_fn: parse_fn,
          workers: 2
        )

      assert {:stopped, ^a} = report.status
      assert hd(report.laws).error =~ "boom"
    end
  end

  test "preview/2 reports what a re-parse would do to enriched rows, persisting nothing" do
    {name, _} = law()
    rows_fn = fn n -> {:ok, [row(n, 1, "One."), row(n, 2, "Two changed.")], law_id(n)} end

    assert %{
             law_name: ^name,
             rows_before: 2,
             rows_after: 2,
             enriched: 2,
             enriched_carried: 1,
             enriched_changed: 1,
             enriched_dropped: 0,
             enriched_ambiguous: 0,
             lost_unchanged: 0
           } = LatReparse.preview(name, rows_fn)

    %{rows: [[text]]} =
      Repo.query!("SELECT text FROM legal_articles WHERE section_id = $1", ["#{name}:reg.2"])

    assert text == "Two."
  end

  test "preview/2 reports an empty parse (a body-less stored document) as an error, not a crash" do
    {name, _} = law()
    rows_fn = fn n -> {:ok, [], law_id(n)} end

    assert %{law_name: ^name, error: "no LAT rows" <> _} = LatReparse.preview(name, rows_fn)
  end
end
