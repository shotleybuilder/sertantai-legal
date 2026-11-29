defmodule SertantaiLegal.Scraper.ChangeVocabulary.MergeTest do
  @moduledoc """
  The law's text joins legislation.gov.uk's record of the same event
  (CV-04, the unjoined worklist): one event placed at two levels is one
  candidate; same-day events by one law are told apart by the amending
  provision the feed names; a record placed below the law's text is found.
  Real cases, trimmed.
  """
  use ExUnit.Case, async: true

  alias SertantaiLegal.Scraper.ChangeVocabulary.{Change, Claim, Merge}

  defp set(key, target, claims),
    do:
      {key, target,
       for({s, a, v} <- claims, do: %Claim{source: s, attribute: a, value: v, ref: key})}

  defp text(key, target, op, law),
    do:
      set(key, target, [
        {:law_text, :operation, op},
        {:law_text, :level, :words},
        {:law_text, :by, law},
        {:commencement, :date, ~D[2020-12-31]}
      ])

  defp feed(key, target, op, law, affecting),
    do:
      set(key, target, [
        {:feed, :operation, op},
        {:feed, :by, law},
        {:feed, :date, ~D[2020-12-31]},
        {:feed, :affecting, affecting}
      ])

  defp alone(changes),
    do: Enum.filter(changes, &(&1.aliases == [&1.key] and String.contains?(&1.key, ":")))

  test "one event placed at two levels is one candidate (RTA 1988 s.48(4A), 2020/16 s.13(2))" do
    changes =
      Merge.merge([
        text("UK_ukpga_2020_16:section-13-2", "s.48(4A)", :substituted, "UK_ukpga_2020_16"),
        feed("key-a", "s.48(4A)", :substituted, "UK_ukpga_2020_16", ["s.13(2)"]),
        set("key-a", "s.48", [{:markup, :operation, :substituted}])
      ])

    assert alone(changes) == []

    assert %{target: "s.48(4A)"} =
             Enum.find(changes, &("UK_ukpga_2020_16:section-13-2" in &1.aliases))
  end

  test "same-day events by one law: the amending provision the feed names decides (SI 2008/1597 reg.21, 2019/696 Sch.12 para.21)" do
    changes =
      Merge.merge([
        text(
          "UK_uksi_2019_696:schedule-12-paragraph-21-a",
          "reg.21",
          :substituted,
          "UK_uksi_2019_696"
        ),
        feed("key-a", "reg.21", :substituted, "UK_uksi_2019_696", ["sch.12.para.21(a)"]),
        feed("key-b", "reg.21", :substituted, "UK_uksi_2019_696", ["sch.12.para.21(d)"])
      ])

    assert alone(changes) == []

    assert %{key: "key-a"} =
             Enum.find(changes, &("UK_uksi_2019_696:schedule-12-paragraph-21-a" in &1.aliases))
  end

  test "a record placed below the law's text is the same event, where it is placed" do
    changes =
      Merge.merge([
        text(
          "UK_uksi_2019_696:schedule-12-paragraph-21-b",
          "reg.21",
          :substituted,
          "UK_uksi_2019_696"
        ),
        feed("key-c", "reg.21(1)(a)", :substituted, "UK_uksi_2019_696", ["sch.12.para.21(b)"])
      ])

    assert alone(changes) == []
    assert [%{key: "key-c", target: "reg.21(1)(a)"}] = changes
  end

  test "with nothing to tell two events apart, the law's text stays its own change (a visible gap)" do
    changes =
      Merge.merge([
        text(
          "UK_uksi_2019_696:schedule-12-paragraph-21-a",
          "reg.21",
          :substituted,
          "UK_uksi_2019_696"
        ),
        feed("key-a", "reg.21", :substituted, "UK_uksi_2019_696", []),
        feed("key-b", "reg.21", :substituted, "UK_uksi_2019_696", [])
      ])

    assert length(alone(changes)) == 1
  end

  test "the law's text meets a legacy markup change (no effect id) by the law its note cites (HSWA 1974 s.53(1))" do
    changes =
      Merge.merge([
        text("UK_ukpga_1987_43:schedule-5", "s.53(1)", :substituted, "UK_ukpga_1987_43"),
        set("d29p5549", "s.53(1)", [
          {:markup, :operation, :inserted},
          {:markup, :cited, "UK_ukpga_1987_43"}
        ])
      ])

    assert [%{key: "d29p5549", aliases: aliases}] = changes
    assert "UK_ukpga_1987_43:schedule-5" in aliases
  end

  test "joined below the provision the law's text names, the law's own placement is kept as a claim" do
    [c] =
      Merge.merge([
        text(
          "UK_uksi_2019_696:schedule-12-paragraph-21-b",
          "reg.21",
          :substituted,
          "UK_uksi_2019_696"
        ),
        feed("key-c", "reg.21(1)(a)", :substituted, "UK_uksi_2019_696", ["sch.12.para.21(b)"])
      ])

    assert SertantaiLegal.Scraper.ChangeVocabulary.Change.value(c, :law_text, :placed) == "reg.21"
  end

  test "one record from each source per event: joined changes don't snowball (RTA 1988 s.89, CDPA 1989/22)" do
    changes =
      Merge.merge([
        set("d29p11050", "s.89", [
          {:markup, :operation, :inserted},
          {:markup, :cited, "UK_ukpga_1989_22"}
        ]),
        set("d29p11046", "s.89", [
          {:markup, :operation, :inserted},
          {:markup, :cited, "UK_ukpga_1989_22"}
        ]),
        text(
          "UK_ukpga_1989_22:schedule-3-paragraph-8-e",
          "s.89(11)",
          :substituted,
          "UK_ukpga_1989_22"
        ),
        text("UK_ukpga_1989_22:section-4-2", "s.89(10)", :substituted, "UK_ukpga_1989_22")
      ])

    # no change holds two markup records or two of the law's instructions
    for c <- changes do
      assert Enum.count(c.aliases, &String.starts_with?(&1, "d29p")) <= 1
      assert Enum.count(Enum.uniq(c.aliases), &String.contains?(&1, ":")) <= 1
    end
  end

  test "two legacy markup records by one law told apart by the provision each note names (HSWA 1974 s.13, Highways Act 1980 Sch.2 para.10(2))" do
    changes =
      Merge.merge([
        text(
          "UK_ukpga_1980_65:schedule-2-paragraph-10-2-a",
          "s.13",
          :substituted,
          "UK_ukpga_1980_65"
        ),
        set("d29p24120", "s.13", [
          {:markup, :operation, :inserted},
          {:markup, :cited, "UK_ukpga_1980_65"},
          {:markup, :affecting, ["sch.2.para.10(2)(b)"]}
        ]),
        set("d29p24227", "s.13", [
          {:markup, :operation, :inserted},
          {:markup, :cited, "UK_ukpga_1980_65"},
          {:markup, :affecting, ["sch.2.para.10(2)(a)"]}
        ])
      ])

    assert %{key: "d29p24227"} =
             Enum.find(changes, &("UK_ukpga_1980_65:schedule-2-paragraph-10-2-a" in &1.aliases))
  end

  test "legacy markup below the law's text is found (TCPA 1990 s.248(3), 1999/29 Sch.22 para.4(4)(b))" do
    changes =
      Merge.merge([
        text(
          "UK_ukpga_1999_29:schedule-22-paragraph-4-4-b",
          "s.248",
          :substituted,
          "UK_ukpga_1999_29"
        ),
        set("d29p19536", "s.248(3)", [
          {:markup, :operation, :inserted},
          {:markup, :cited, "UK_ukpga_1999_29"},
          {:markup, :affecting, ["sch.22.para.4(4)(a)"]}
        ]),
        set("d29p19540", "s.248(3)", [
          {:markup, :operation, :inserted},
          {:markup, :cited, "UK_ukpga_1999_29"},
          {:markup, :affecting, ["sch.22.para.4(4)(b)"]}
        ])
      ])

    assert %{key: "d29p19540"} =
             Enum.find(changes, &("UK_ukpga_1999_29:schedule-22-paragraph-4-4-b" in &1.aliases))
  end

  test "one instruction with several targets joins the event at each (TCPA 1990 s.65(1), 2016/22 Sch.12 para.9)" do
    changes =
      Merge.merge([
        text(
          "UK_ukpga_2016_22:schedule-12-paragraph-9",
          "s.65(1)(a)",
          :inserted,
          "UK_ukpga_2016_22"
        ),
        text(
          "UK_ukpga_2016_22:schedule-12-paragraph-9",
          "s.65(1)(b)",
          :inserted,
          "UK_ukpga_2016_22"
        ),
        feed("key-e", "s.65", :inserted, "UK_ukpga_2016_22", ["sch.12.para.9"])
      ])

    assert alone(changes) == []
  end

  test "an instruction the feed records per place never lends one place's effect to another (EPA s.78G(3)(a), SSI 2005/658 reg.2(2))" do
    key = "UK_ssi_2005_658:regulation-2-2"

    changes =
      Merge.merge([
        text(key, "s.78A(7)(b)(i)", :substituted, "UK_ssi_2005_658"),
        text(key, "s.78G(3)(a)", :substituted, "UK_ssi_2005_658"),
        feed("key-a", "s.78A(7)(b)(i)", :substituted, "UK_ssi_2005_658", ["reg.2(2)"]),
        feed("key-c", "s.78C(10)(b)", :substituted, "UK_ssi_2005_658", ["reg.2(2)"]),
        feed("key-b", "s.78G(3)(a)", :substituted, "UK_ssi_2005_658", ["reg.2(6)(b)"])
      ])

    assert Enum.map(changes, &{&1.key, &1.target}) |> Enum.sort() == [
             {key, "s.78G(3)(a)"},
             {"key-a", "s.78A(7)(b)(i)"},
             {"key-b", "s.78G(3)(a)"},
             {"key-c", "s.78C(10)(b)"}
           ]
  end

  test "an instruction's placement where the event already sits is that change, not a second (TCPA 1990 s.97(1))" do
    changes =
      Merge.merge([
        text(
          "UK_ukpga_2016_22:schedule-12-paragraph-9",
          "s.65(1)(a)",
          :inserted,
          "UK_ukpga_2016_22"
        ),
        text(
          "UK_ukpga_2016_22:schedule-12-paragraph-9",
          "s.65(1)(b)",
          :inserted,
          "UK_ukpga_2016_22"
        ),
        feed("key-e", "s.65", :inserted, "UK_ukpga_2016_22", ["sch.12.para.9"]),
        feed("key-e", "s.65(1)(b)", :inserted, "UK_ukpga_2016_22", ["sch.12.para.9"])
      ])

    keys = Enum.map(changes, &{&1.key, &1.target})
    assert keys == Enum.uniq(keys)
    assert alone(changes) == []
  end

  test "a whole provision the law's text makes below a words change stays its own (HSWA s.51A(2)(c), 2011 c.13 Sch.16 para 119(2)(b), CV-S06 seed 33)" do
    key = "UK_ukpga_2011_13:schedule-16-paragraph-119-2-b"

    quoted =
      set(key, "s.51A(2)(c)(ii)", [
        {:law_text, :operation, :substituted},
        {:law_text, :level, :provision},
        {:law_text, :by, "UK_ukpga_2011_13"},
        {:commencement, :date, ~D[2020-12-31]}
      ])

    feed =
      set("key-0000000000000000000000000000c0", "s.51A(2)(c)", [
        {:feed, :operation, :substituted},
        {:feed, :level, :words},
        {:feed, :by, "UK_ukpga_2011_13"},
        {:feed, :date, ~D[2020-12-31]},
        {:feed, :affecting, ["sch.16.para.119(2)(b)"]},
        {:markup, :operation, :substituted},
        {:markup, :level, :words}
      ])

    changes =
      Merge.merge([quoted, text(key, "s.51A(2)(c)", :substituted, "UK_ukpga_2011_13"), feed])

    c = Enum.find(changes, &(&1.target == "s.51A(2)(c)"))
    refute :provision in Change.values(c, :law_text, :level)
    assert Enum.any?(changes, &(&1.target == "s.51A(2)(c)(ii)"))
  end

  describe "a row a whole substitution no longer makes (Waste, Water and Climate: Merge, Decision 3)" do
    # asp 2019/15 s.18 on asp 2009/12 s.33: "For section 33 … substitute—";
    # the new section has no (2A)(c), so the law's text ends it (#dropped);
    # the feed's one effect substitutes s.33
    @by "UK_asp_2019_15"
    @sub "UK_asp_2019_15:section-18"

    defp substitution_and_dropped,
      do:
        Merge.merge([
          set("key-5f5766", "s.33", [
            {:feed, :operation, :substituted},
            {:feed, :level, :provision},
            {:feed, :by, @by},
            {:feed, :date, ~D[2020-03-23]},
            {:feed, :affecting, ["s.18"]},
            {:markup, :operation, :substituted},
            {:markup, :level, :provision},
            {:markup, :cited, @by}
          ]),
          # the feed also records the pieces, each its own effect citing s.18
          set("key-2a", "s.33(2A)", [
            {:feed, :operation, :substituted},
            {:feed, :level, :provision},
            {:feed, :by, @by},
            {:feed, :date, ~D[2020-03-23]},
            {:feed, :affecting, ["s.18"]}
          ]),
          set("key-2za", "s.33(2ZA)", [
            {:feed, :operation, :substituted},
            {:feed, :level, :provision},
            {:feed, :by, @by},
            {:feed, :date, ~D[2020-03-23]},
            {:feed, :affecting, ["s.18"]}
          ]),
          set("#{@sub}#dropped", "s.33(2A)(c)", [
            {:law_text, :operation, :repealed},
            {:law_text, :level, :provision},
            {:law_text, :by, @by},
            {:commencement, :date, ~D[2020-03-23]}
          ]),
          set(@sub, "s.33", [
            {:law_text, :operation, :substituted},
            {:law_text, :level, :provision},
            {:law_text, :by, @by},
            {:commencement, :date, ~D[2020-03-23]}
          ])
        ])

    test "the law's substitution joins the feed's effect on the provision it names" do
      changes = substitution_and_dropped()

      assert %{target: "s.33"} =
               Enum.find(changes, &(@sub in &1.aliases and &1.key == "key-5f5766"))
    end

    test "the dropped row's ending stays its own change on its row, never lent to the parent's effect" do
      changes = substitution_and_dropped()

      assert [%{target: "s.33(2A)(c)", aliases: ["#{@sub}#dropped"]}] =
               Enum.filter(changes, &("#{@sub}#dropped" in &1.aliases))
    end
  end

  describe "one feed effect naming the record's own amending provision (Waste, Water and Climate: Merge, Decision 4)" do
    # WSI 2013/755 Sch.2 para.265(2)(a) on WRA 1991 s.15(1): five feed effects
    # by the law on s.15(1), two naming para.265(2), one each (a), (b), (c)
    @wsi "UK_wsi_2013_755"

    defp fed(key, op, affecting),
      do:
        set(key, "s.15(1)", [
          {:feed, :operation, op},
          {:feed, :level, :words},
          {:feed, :by, @wsi},
          {:feed, :date, ~D[2013-04-01]},
          {:feed, :affecting, [affecting]}
        ])

    defp law_text(element, op),
      do:
        set("#{@wsi}:#{element}", "s.15(1)", [
          {:law_text, :operation, op},
          {:law_text, :level, :words},
          {:law_text, :by, @wsi},
          {:commencement, :date, ~D[2013-04-01]}
        ])

    defp five(record),
      do:
        Merge.merge([
          fed("key-1818", :substituted, "sch.2.para.265(2)"),
          fed("key-f6fb", :inserted, "sch.2.para.265(2)"),
          fed("key-1836", :inserted, "sch.2.para.265(2)(a)"),
          fed("key-b821", :substituted, "sch.2.para.265(2)(b)"),
          fed("key-6193", :inserted, "sch.2.para.265(2)(c)"),
          record
        ])

    test "the one effect naming para.265(2)(a) exactly is the record's partner" do
      changes = five(law_text("schedule-2-paragraph-265-2-a", :inserted))

      assert %{key: "key-1836"} =
               Enum.find(changes, &("#{@wsi}:schedule-2-paragraph-265-2-a" in &1.aliases))
    end

    test "two effects naming it exactly stay several: the record stays apart" do
      changes =
        Merge.merge([
          fed("key-d612", :substituted, "sch.7.para.68(2)"),
          fed("key-239d", :substituted, "sch.7.para.68(2)"),
          law_text("schedule-7-paragraph-68-2", :substituted)
        ])

      assert %{key: "#{@wsi}:schedule-7-paragraph-68-2"} =
               Enum.find(changes, &("#{@wsi}:schedule-7-paragraph-68-2" in &1.aliases))
    end
  end
end
