defmodule SertantaiLegal.Legal.DuplicateLawTest do
  use SertantaiLegal.DataCase

  alias SertantaiLegal.Legal.{DuplicateLaw, LegalRegister}
  alias SertantaiLegal.Repo
  alias SertantaiLegal.Scraper.LatPersister

  defp law(type, number, title \\ "Test (Wales) Regulations") do
    LegalRegister
    |> Ash.Changeset.for_create(:create, %{
      country: "uk",
      name: "UK_#{type}_2099_#{number}",
      title_en: title,
      type_code: type,
      year: 2099,
      number: "#{number}"
    })
    |> Ash.create!()
  end

  defp rows(law, texts) do
    rows =
      for {text, n} <- Enum.with_index(texts, 1) do
        %{
          section_id: "#{law.name}:reg.#{n}",
          law_name: law.name,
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
          sort_key: "001.000.000.000.000~",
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

    {:ok, _} = LatPersister.persist(rows, law.name, law.id)
  end

  defp q(sql, params), do: Repo.query!(sql, params).rows

  defp applicability(org, law_name, source) do
    q(
      "INSERT INTO org_applicabilities (organization_id, law_name, status, source) VALUES ($1, $2, 'yes', $3)",
      [org, law_name, source]
    )
  end

  setup do
    n = System.unique_integer([:positive])
    %{n: n, uksi: law("uksi", n), wsi: law("wsi", n)}
  end

  test "welsh_pairs/0: same number and title; another law sharing the number is not a pair" do
    n = System.unique_integer([:positive])
    law("uksi", n, "Sea Fisheries Regulations")
    law("wsi", n, "Digital Waste Tracking (Wales) Regulations")
    pairs = DuplicateLaw.welsh_pairs()
    refute {"UK_uksi_2099_#{n}", "UK_wsi_2099_#{n}"} in pairs
  end

  test "welsh_pairs/0: a law held under both names with one title is a pair", %{uksi: u, wsi: w} do
    assert {u.name, w.name} in DuplicateLaw.welsh_pairs()
  end

  test "no pairs: the plan and the merge are empty, and write nothing" do
    assert DuplicateLaw.plan([]) == %{pairs: [], renames: []}
    assert DuplicateLaw.merge!([]) == %{pairs: [], renames: []}
  end

  test "a pair whose from is not in the register raises before any write", %{wsi: w} do
    rows(w, ["One."])
    from = String.replace(w.name, "UK_wsi_", "UK_uksi_")
    Repo.query!("DELETE FROM legal_register WHERE name = $1", [from])

    assert_raise ArgumentError, ~r/#{from} is not in the register/, fn ->
      DuplicateLaw.merge!([{from, w.name}])
    end

    assert [[1]] = q("SELECT count(*) FROM legal_articles WHERE law_name = $1", [w.name])
  end

  test "a control mapped under both names keeps the wsi mapping; others move", %{uksi: u, wsi: w} do
    rows(u, ["One.", "Two."])
    rows(w, ["One.", "Two."])

    [[control]] =
      q(
        "INSERT INTO controls (control_id, law_name, inserted_at, updated_at) SELECT 'CTL-' || $1, $2, now(), now() RETURNING id",
        [System.unique_integer([:positive]) |> to_string(), w.name]
      )

    for {law, reg} <- [{u, 1}, {w, 1}, {u, 2}] do
      q(
        "INSERT INTO control_mappings (control_id, law_name, section_id, inserted_at, updated_at) VALUES ($1, $2, $3, now(), now())",
        [control, law.name, "#{law.name}:reg.#{reg}"]
      )
    end

    DuplicateLaw.merge!([{u.name, w.name}])

    assert q(
             "SELECT section_id FROM control_mappings WHERE control_id = $1 ORDER BY 1",
             [control]
           ) == [["#{w.name}:reg.1"], ["#{w.name}:reg.2"]]
  end

  test "a definition dropped as doubled has its links moved to the wsi definition first",
       %{uksi: u, wsi: w} do
    other = law("uksi", System.unique_integer([:positive]), "Other Regulations")
    rows(w, ["One."])

    [[fu], [fw], [fo]] =
      for {law, term} <- [{u, "ship"}, {w, "ship"}, {other, "ship"}] do
        [row] =
          q(
            "INSERT INTO legislative_definitions (id, term, definition, law_name, section_id, inserted_at, updated_at) VALUES (gen_random_uuid(), $1, 'a vessel', $2, $3, now(), now()) RETURNING id",
            [term, law.name, "#{law.name}:reg.1"]
          )

        row
      end

    q(
      "INSERT INTO definition_links (child_definition_id, root_definition_id, inserted_at) VALUES ($1, $2, now())",
      [fo, fu]
    )

    DuplicateLaw.merge!([{u.name, w.name}])

    assert q("SELECT count(*) FROM legislative_definitions WHERE id = $1", [fu]) == [[0]]

    assert q("SELECT root_definition_id FROM definition_links WHERE child_definition_id = $1", [
             fo
           ]) == [[fw]]
  end

  test "a law name inside json is renamed", %{uksi: u, wsi: w} do
    rows(w, ["One."])
    session = "s#{System.unique_integer([:positive])}"

    q(
      "INSERT INTO scrape_session_records (id, session_id, law_name, \"group\", parsed_data, inserted_at, updated_at) VALUES (gen_random_uuid(), $1, $2, '1', $3, now(), now())",
      [session, "UK_x", %{"enacted_by" => [u.name]}]
    )

    DuplicateLaw.merge!([{u.name, w.name}])

    assert q("SELECT parsed_data FROM scrape_session_records WHERE session_id = $1", [session]) ==
             [[%{"enacted_by" => [w.name]}]]
  end

  test "rows held only under the uksi name move to the wsi name, section ids and law_id with them",
       %{uksi: u, wsi: w} do
    rows(u, ["One.", "Two."])
    other = law("uksi", System.unique_integer([:positive]), "Other Regulations")

    q("UPDATE legal_register SET enacting = $1 WHERE id::text = $2", [
      [u.name, w.name, "UK_x"],
      other.id
    ])

    plan = hd(DuplicateLaw.plan([{u.name, w.name}]).pairs)
    assert %{from: 2, to: 0, drop: 0} = Enum.find(plan.drops, &(&1.table == "legal_articles"))
    # the plan writes nothing
    assert [[2]] = q("SELECT count(*) FROM legal_articles WHERE law_name = $1", [u.name])

    DuplicateLaw.merge!([{u.name, w.name}])

    assert q(
             "SELECT section_id, law_id::text FROM legal_articles WHERE law_name = $1 ORDER BY 1",
             [w.name]
           ) ==
             [["#{w.name}:reg.1", w.id], ["#{w.name}:reg.2", w.id]]

    assert [[0]] = q("SELECT count(*) FROM legal_articles WHERE law_name = $1", [u.name])
    assert [] = q("SELECT 1 FROM uk_lrt WHERE name = $1", [u.name])
    # an array keeps the first of each value
    assert [[[_, _] = enacting]] =
             q("SELECT enacting FROM legal_register WHERE id::text = $1", [other.id])

    assert enacting == [w.name, "UK_x"]
  end

  test "a law parsed under both names keeps the wsi rows", %{uksi: u, wsi: w} do
    rows(u, ["Old one.", "Old two.", "Old three."])
    rows(w, ["One."])

    plan = hd(DuplicateLaw.plan([{u.name, w.name}]).pairs)
    assert %{from: 3, to: 1, drop: 3} = Enum.find(plan.drops, &(&1.table == "legal_articles"))

    # the uksi parse's own record goes with its rows, never into the wsi law
    q(
      "INSERT INTO lat_section_id_renames (law_name, old_section_id, new_section_id, status, reparse_id) VALUES ($1, $2, $3, 'renamed', gen_random_uuid())",
      [u.name, "#{u.name}:reg.9", "#{u.name}:reg.10"]
    )

    assert %{drop: 1} =
             hd(DuplicateLaw.plan([{u.name, w.name}]).pairs).drops
             |> Enum.find(&(&1.table == "lat_section_id_renames"))

    DuplicateLaw.merge!([{u.name, w.name}])
    assert [["One."]] = q("SELECT text FROM legal_articles WHERE law_name = $1", [w.name])
    assert [[0]] = q("SELECT count(*) FROM lat_section_id_renames WHERE law_name = $1", [w.name])
  end

  test "an applicability under both names for one organisation keeps the wsi one; another moves",
       %{uksi: u, wsi: w} do
    [a, b] = for _ <- 1..2, do: Ecto.UUID.bingenerate()
    applicability(a, u.name, "enhesa_import")
    applicability(a, w.name, "bms_import")
    applicability(b, u.name, "enhesa_import")

    assert %{from: 2, to: 1, drop: 1} =
             hd(DuplicateLaw.plan([{u.name, w.name}]).pairs).drops
             |> Enum.find(&(&1.table == "org_applicabilities"))

    DuplicateLaw.merge!([{u.name, w.name}])

    assert q("SELECT source FROM org_applicabilities WHERE law_name = $1 ORDER BY 1", [w.name]) ==
             [["bms_import"], ["enhesa_import"]]
  end

  test "two pairs merge in one pass; pairs that are not one type swap are refused", %{
    uksi: u,
    wsi: w
  } do
    n = System.unique_integer([:positive])
    {u2, w2} = {law("uksi", n), law("wsi", n)}
    rows(u, ["One."])
    rows(u2, ["Two."])

    plan = DuplicateLaw.merge!([{u.name, w.name}, {u2.name, w2.name}])
    assert %{column: "legal_articles.law_name", rows: 2} in plan.renames

    assert [[1]] = q("SELECT count(*) FROM legal_articles WHERE law_name = $1", [w2.name])

    assert_raise ArgumentError, fn ->
      DuplicateLaw.plan([{u.name, "UK_ssi_2099_1"}, {u2.name, w2.name}])
    end

    assert_raise ArgumentError, fn -> DuplicateLaw.plan([{u.name, "UK_wsi_2098_1"}]) end
  end

  test "a longer number starting with the name is left alone", %{n: n, uksi: u, wsi: w} do
    longer = law("uksi", "#{n}0", "Longer Regulations")
    rows(longer, ["One."])
    DuplicateLaw.merge!([{u.name, w.name}])
    assert [[1]] = q("SELECT count(*) FROM legal_articles WHERE law_name = $1", [longer.name])
  end
end
