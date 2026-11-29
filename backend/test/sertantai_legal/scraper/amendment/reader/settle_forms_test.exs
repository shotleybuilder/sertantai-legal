defmodule SertantaiLegal.Scraper.Amendment.Reader.SettleFormsTest do
  @moduledoc """
  Misreads the Settle write's gates found after the reader sessions
  (Waste, Water and Climate: Amending-law reader, 2026-11-28). Each case is
  the law's real wording.
  """
  use ExUnit.Case, async: true

  alias SertantaiLegal.Scraper.AmendingLaw.Doc
  alias SertantaiLegal.Scraper.Amendment.Reader

  @shipments Reader.law_ref("UK_eur_2006_1013", "Regulation (EC) No 1013/2006", "art")
  @prtr Reader.law_ref("UK_eur_2006_166", "Regulation (EC) No 166/2006", "art")

  defp doc(amending, body),
    do:
      Doc.new(amending, [
        ~s(<Legislation><Secondary><Body>#{body}</Body></Secondary></Legislation>)
      ])

  defp targets(doc, id, laws),
    do: doc |> Reader.read(id, %{}, laws) |> Enum.flat_map(& &1.targets)

  describe "a lettered Article keeps its letter" do
    # SI 2019/590 reg.98 on the waste shipments Regulation
    @reg98 ~S|<P1 id="regulation-97"><P1para><Text>Regulation (EC) No 1013/2006 of the European Parliament and of the Council on shipments of waste is amended as follows.</Text></P1para></P1><P1 id="regulation-98"><P1para><Text>Omit Article 58a.</Text></P1para></P1>|

    test "\"Omit Article 58a.\" repeals Article 58a, not Article 58 (SI 2019/590 reg.98)" do
      ts = targets(doc("UK_uksi_2019_590", @reg98), "regulation-98", [@shipments])
      assert ts == ["art.Article 58a"]
    end

    # SI 2018/1407 reg.2(16) on the PRTR Regulation
    @reg2 ~S|<P1 id="regulation-2"><P1para><P2 id="regulation-2-1"><P2para><Text>Regulation (EC) No 166/2006 of the European Parliament and of the Council concerning the establishment of a European Pollutant Release and Transfer Register is amended as follows.</Text></P2para></P2><P2 id="regulation-2-16"><P2para><Text>Omit Articles 18a, 20, 21 and 22.</Text></P2para></P2></P1para></P1>|

    test "\"Omit Articles 18a, 20, 21 and 22.\" keeps 18a and every later item (SI 2018/1407 reg.2(16))" do
      ts = targets(doc("UK_uksi_2018_1407", @reg2), "regulation-2-16", [@prtr])

      for t <- ["art.Article 18a", "art.Article 20", "art.Article 21", "art.Article 22"],
          do: assert(t in ts, "#{t} not in #{inspect(ts)}")

      refute "art.Article 18" in ts
    end

    test "\"Omit Articles 5a to 5c.\" is the range of lettered Articles, never Article 5 (SI 2025/100 art.16)" do
      body =
        ~S|<P1 id="article-15"><P1para><Text>Regulation (EC) No 166/2006 of the European Parliament and of the Council is amended as follows.</Text></P1para></P1><P1 id="article-16"><P1para><Text>Omit Articles 5a to 5c.</Text></P1para></P1>|

      ts = targets(doc("UK_uksi_2025_100", body), "article-16", [@prtr])
      refute "art.Article 5" in ts
      assert Enum.any?(ts, &String.contains?(&1, "Article 5a")), inspect(ts)
    end
  end

  describe "an inserted EU Article's own number" do
    @ets Reader.law_ref(
           "UK_eur_2019_1842",
           "Commission Implementing Regulation (EU) 2019/1842",
           "art"
         )
    @glass Reader.law_ref("UK_eudn_2001_171", "Commission Decision 2001/171/EC", "art")
    @clp Reader.law_ref("UK_eur_2008_1272", "Regulation (EC) No 1272/2008", "art")

    @lead ~S|<P1 id="article-1"><P1para><Text>Commission Implementing Regulation (EU) 2019/1842 is amended as follows.</Text></P1para></P1>|

    defp quoted(id, words, quote),
      do:
        ~s|<P1 id="#{id}"><P1para><Text>#{words}</Text><BlockAmendment Context="unknown" Format="double" TargetClass="unknown" TargetSubClass="unknown">#{quote}</BlockAmendment></P1para></P1>|

    @paras ~S|<P1><Pnumber PuncAfter=".">1</Pnumber><P1para><Text>Where the regulator gives a notice under paragraph 2 …</Text></P1para></P1><P1><Pnumber PuncAfter=".">2</Pnumber><P1para><Text>A notice under this paragraph …</Text></P1para></P1>|

    test "a Pblock titled \"Article 2a\" inserts Article 2a and its paragraphs (SI 2025/100 art.12)" do
      body =
        @lead <>
          quoted(
            "article-12",
            "After Article 2 insert—",
            ~s|<Pblock><Title><Emphasis>Article 2a</Emphasis></Title><PsubBlock><Title>Sub-installation to be treated as ceasing operation</Title>#{@paras}</PsubBlock></Pblock>|
          )

      ts = targets(doc("UK_uksi_2025_100", body), "article-12", [@ets])
      assert "art.Article 2a" in ts, inspect(ts)
      assert "art.Article 2a(1)" in ts
      refute "art.Article 1" in ts
      refute "art.Article 2" in ts
    end

    test "a quote numbered \"<Number>Article 7a</Number>\" inserts Article 7a (SI 2020/1418 reg.3(9))" do
      cars = Reader.law_ref("UK_eur_2019_631", "Regulation (EU) 2019/631", "art")

      body =
        ~S|<P1 id="regulation-2"><P1para><Text>Regulation (EU) 2019/631 of the European Parliament and of the Council is amended as follows.</Text></P1para></P1>| <>
          quoted(
            "regulation-3",
            "After Article 7 insert—",
            ~s|<Pblock><Number>Article 7a</Number><Title>Appeals</Title>#{@paras}</Pblock>|
          )

      ts = targets(doc("UK_uksi_2020_1418", body), "regulation-3", [cars])
      assert "art.Article 7a" in ts, inspect(ts)
      refute "art.Article 1" in ts
    end

    test "\"<Number>Article A1</Number>\" before Article 1 inserts Article A1 (SI 2019/620 reg.14(2))" do
      body =
        ~S|<P1 id="regulation-14"><P1para><P2 id="regulation-14-1"><P2para><Text>Commission Decision 2001/171/EC establishing the conditions for a derogation for glass packaging is amended as follows.</Text></P2para></P2></P1para></P1>| <>
          quoted(
            "regulation-14-2",
            "Before Article 1, insert—",
            ~s|<Pblock><Number>Article A1</Number><P1group><Title/>#{@paras}</P1group></Pblock>|
          )

      ts = targets(doc("UK_uksi_2019_620", body), "regulation-14-2", [@glass])
      assert "art.Article A1" in ts, inspect(ts)
      refute "art.Article 1" in ts
    end

    test "a group titled \"Article 37A Procedure …\" inserts Article 37A (SI 2019/720 Sch.2 para.34)" do
      body =
        ~S|<P1 id="regulation-1"><P1para><Text>Regulation (EC) No 1272/2008 is amended as follows.</Text></P1para></P1>| <>
          quoted(
            "regulation-34",
            "After Article 37 insert—",
            ~s|<P1group><Title>Article 37A Procedure for mandatory classification and labelling of substances</Title>#{@paras}</P1group>|
          )

      ts = targets(doc("UK_uksi_2019_720", body), "regulation-34", [@clp])
      assert "art.Article 37A" in ts, inspect(ts)
      refute "art.Article 1" in ts
    end

    test "a group title naming another Article keeps the quote's own number (NISI 2007/611 art.7(1))" do
      order =
        Reader.law_ref(
          "UK_nisi_1997_2778",
          "Waste and Contaminated Land (Northern Ireland) Order",
          "reg"
        )

      body =
        ~S|<P1 id="article-7"><P1para><P2 id="article-7-1"><P2para><Text>After Article 5B of the Waste and Contaminated Land (Northern Ireland) Order 1997 (inserted by Article 6) insert—</Text><BlockAmendment TargetClass="secondary" TargetSubClass="order" Context="main" Format="default"><P1group><Title>Article 4 offences: clean-up costs</Title><P1><Pnumber>5C</Pnumber><P1para><P2><Pnumber>1</Pnumber><P2para><Text>Paragraph (2) applies where a person is convicted of an offence under Article 4.</Text></P2para></P2></P1para></P1></P1group></BlockAmendment></P2para></P2></P1para></P1>|

      ts = targets(doc("UK_nisi_2007_611", body), "article-7-1", [order])
      assert "reg.5C" in ts, inspect(ts)
      refute Enum.any?(ts, &String.starts_with?(&1, "reg.4")), inspect(ts)
    end
  end

  describe "an EU paragraph inserted after a paragraph" do
    @ods Reader.law_ref("UK_eur_2009_1005", "Regulation (EC) No 1005/2009", "art")

    # SI 2019/583 reg.4 on the ozone-depleting substances Regulation
    @reg4 ~S|<P1 id="regulation-3"><P1para><Text>Regulation (EC) No 1005/2009 of the European Parliament and of the Council on substances that deplete the ozone layer is amended as follows.</Text></P1para></P1><P1 id="regulation-4"><P1para><P2 id="regulation-4-1"><P2para><Text>Article 3 is amended as follows.</Text></P2para></P2><P2 id="regulation-4-2"><P2para><Text>After paragraph 3 insert—</Text><BlockAmendment Context="unknown" Format="double" TargetClass="unknown" TargetSubClass="unknown"><P1><Pnumber>3A</Pnumber><P1para><Text>‘part of Great Britain’ means, as the case may be, England, Scotland or Wales;</Text></P1para></P1><P1><Pnumber>3B</Pnumber><P1para><Text>‘Scotland’ is to be construed in accordance with section 126(1) and (2) of the Scotland Act 1998;</Text></P1para></P1></BlockAmendment></P2para></P2></P1para></P1>|

    test "\"Article 3 is amended … After paragraph 3 insert— 3A …\" inserts Article 3(3A), never Article 3A (SI 2019/583 reg.4(2))" do
      ts = targets(doc("UK_uksi_2019_583", @reg4), "regulation-4-2", [@ods])
      assert "art.Article 3(3A)" in ts, inspect(ts)
      assert "art.Article 3(3B)" in ts
      refute "art.Article 3A" in ts
    end
  end

  describe "a table of places with numbered columns" do
    @weee Reader.law_ref(
            "UK_uksi_2013_3113",
            "Waste Electrical and Electronic Equipment Regulations",
            "reg"
          )

    # SI 2014/1771 reg.3(3) and Sch.2 Pts 1 and 2 (abridged: their first rows)
    @body ~S|<P1 id="regulation-3"><P1para><P2 id="regulation-3-1"><P2para><Text>The Waste Electrical and Electronic Equipment Regulations 2013 are amended as follows.</Text></P2para></P2><P2 id="regulation-3-3"><P2para><Text>In the regulations set out in schedule 2 to these Regulations, substitute the word ‘will’ for ‘must;’ as set out in column 3 of that schedule.</Text></P2para></P2></P1para></P1>|
    @sch2 ~S|<Schedule id="schedule-2"><Number>SCHEDULE 2</Number><TitleBlock><Title>Provisions in which specific uses of the word ‘will’ are substituted by the word ‘must’ as set out in this schedule</Title></TitleBlock><ScheduleBody><Part id="schedule-2-part-1"><Number>PART 1</Number><Title>Regulations</Title><Tabular><table xmlns="http://www.w3.org/1999/xhtml" cols="3"><thead><tr><th>(1)</th><th>(2)</th><th>(3)</th></tr></thead><tbody><tr><td>Regulation</td><td>Provision</td><td>Use of the word ‘will’ to be substituted for ‘must’</td></tr><tr><td>11</td><td>(7)</td><td>The first time that it appears</td></tr><tr><td/><td>(8)</td><td>The third time that it appears</td></tr><tr><td>16</td><td>(3)</td><td>The only time that it appears</td></tr><tr><td/><td>(4)</td><td>Both times that it appears</td></tr></tbody></table></Tabular></Part><Part id="schedule-2-part-2"><Number>PART 2</Number><Title>Schedules</Title><Tabular><table xmlns="http://www.w3.org/1999/xhtml" cols="3"><thead><tr><th>(1)</th><th>(2)</th><th>(3)</th></tr></thead><tbody><tr><td>Schedule</td><td>Paragraph</td><td>Use of the word ‘will’ to be substituted for ‘must’</td></tr><tr><td>10</td><td>19</td><td>The only time that it appears</td></tr><tr><td/><td>20</td><td>The only time that it appears</td></tr></tbody></table></Tabular></Part></ScheduleBody></Schedule>|

    test "a table's column numbers \"(1) (2) (3)\" are no places (SI 2014/1771 reg.3(3))" do
      d =
        Doc.new("UK_uksi_2014_1771", [
          ~s(<Legislation><Secondary><Body>#{@body}</Body></Secondary></Legislation>),
          ~s(<Legislation><Secondary><Schedules>#{@sch2}</Schedules></Secondary></Legislation>)
        ])

      ts = targets(d, "regulation-3-3", [@weee])

      for t <- ~w[reg.11(7) reg.11(8) reg.16(3) reg.16(4)],
          do: assert(t in ts, "#{t} not in #{inspect(ts)}")

      for t <- ~w[reg.11(1) reg.11(2) reg.16(1) reg.16(2)],
          do: refute(t in ts, "#{t} in #{inspect(ts)}")
    end
  end

  describe "a Schedule of modifications" do
    @explosives Reader.law_ref("UK_ukpga_1875_17", "Explosives Act", "s")

    # SI 1974/1885 reg.2 and Sch.2 (abridged), on the Explosives Act 1875
    @reg2 ~S|<P1 id="regulation-2"><P1para><Text>In the Explosives Act 1875 (“the 1875 Act”)—</Text><P3 id="regulation-2-a"><Pnumber>a</Pnumber><P3para><Text>the provisions mentioned in column 1 of Schedule 1 to these Regulations are hereby repealed to the extent specified in column 2 of that Schedule; and</Text></P3para></P3><P3 id="regulation-2-b"><Pnumber>b</Pnumber><P3para><Text>the provisions mentioned in Schedule 2 to these Regulations shall have effect subject to the modifications specified in that Schedule.</Text></P3para></P3></P1para></P1>|
    @sch2 ~S|<Schedule id="schedule-2"><Number>SCHEDULE 2</Number><TitleBlock><Title>THE EXPLOSIVES ACT 1875</Title></TitleBlock><Reference>Regulation 2(b)</Reference><ScheduleBody><Pblock id="schedule-2-crossheading-modifications"><Title>Modifications</Title><P1 id="schedule-2-paragraph-1"><Pnumber>1</Pnumber><P1para><Text>In section 4, for the words from <InlineAmendment>“Where gunpowder is manufactured”</InlineAmendment> to the end of the section there shall be substituted the words <InlineAmendment>“Where gunpowder is manufactured at an unauthorised place, the person so manufacturing shall be guilty of an offence.”</InlineAmendment></Text></P1para></P1><P1 id="schedule-2-paragraph-5"><Pnumber>5</Pnumber><P1para><Text>In sections 9, 24, 60, 61, 64, 74 and 86 for the references to a government inspector there shall be substituted references to an inspector appointed by the Health and Safety Executive.</Text></P1para></P1></Pblock></ScheduleBody></Schedule>|

    defp explosives(reference),
      do:
        Doc.new("UK_uksi_1974_1885", [
          ~s(<Legislation><Secondary><Body>#{@reg2}</Body></Secondary></Legislation>),
          ~s(<Legislation><Secondary><Schedules>#{String.replace(@sch2, "Regulation 2(b)", reference)}</Schedules></Secondary></Legislation>)
        ])

    test "\"shall have effect subject to the modifications specified in that Schedule\" changes no text (SI 1974/1885 reg.2(b))" do
      assert Reader.read(explosives("Regulation 2(b)"), "regulation-2-b", %{}, [@explosives]) ==
               []
    end

    test "the Schedule's \"for … there shall be substituted …\" are modifications, never text changes (SI 1974/1885 Sch.2 paras 1, 5)" do
      d = explosives("Regulation 2(b)")
      assert Reader.read(d, "schedule-2-paragraph-1", %{}, [@explosives]) == []
      assert Reader.read(d, "schedule-2-paragraph-5", %{}, [@explosives]) == []
    end

    test "a Schedule another provision gives effect to is read as ever" do
      d = explosives("Regulation 2(a)")

      assert [%{operation: :substituted}] =
               Reader.read(d, "schedule-2-paragraph-1", %{}, [@explosives])
    end
  end

  describe "an EU Article's bare paragraph under a lead (step close)" do
    @reach Reader.law_ref("UK_eur_2006_1907", "Regulation (EC) No 1907/2006", "art")
    @gas Reader.law_ref("UK_eur_2019_661", "Regulation (EU) 2019/661", "art")

    # SI 2019/590 reg.91(1), (4) on the waste shipments Regulation's Article 50
    test "\"In paragraph 2a\" under \"Article 50 is amended\" places 50(2a) (SI 2019/590 reg.91(4))" do
      body =
        ~S|<P1 id="regulation-90"><P1para><Text>Regulation (EC) No 1013/2006 of the European Parliament and of the Council on shipments of waste is amended as follows.</Text></P1para></P1><P1 id="regulation-91"><P1para><P2 id="regulation-91-1"><P2para><Text>Article 50 is amended as follows.</Text></P2para></P2><P2 id="regulation-91-4"><P2para><Text>In paragraph 2a, for the first sentence substitute—</Text><BlockAmendment TargetClass="unknown" TargetSubClass="unknown" Context="unknown" Format="double"><Text>The Secretary of State shall ensure that one or more plans are maintained.</Text></BlockAmendment></P2para></P2></P1para></P1>|

      ts = targets(doc("UK_uksi_2019_590", body), "regulation-91-4", [@shipments])
      assert ts == ["art.Article 50(2a)"], inspect(ts)
    end

    # SI 2021/543 reg.3(3)(b) on Regulation 2019/661's Article 3
    test "\"in paragraph 2, …, for … and for … substitute\" keeps 3(2) for the second change (SI 2021/543 reg.3(3)(b))" do
      body =
        ~S|<P1 id="regulation-2"><P1para><Text>Regulation (EU) 2019/661 of the European Parliament and of the Council ensuring the smooth functioning of the electronic registry for quotas is amended as follows.</Text></P1para></P1><P1 id="regulation-3"><P1para><P2 id="regulation-3-3"><P2para><Text>In Article 3—</Text><P3 id="regulation-3-3-b"><P3para><Text>in paragraph 2, in the introduction, for “Union” substitute “United Kingdom” and for “Commission” substitute “appropriate regulator”;</Text></P3para></P3></P2para></P2></P1para></P1>|

      ts = targets(doc("UK_uksi_2021_543", body), "regulation-3-3-b", [@gas])
      assert ts != [] and Enum.all?(ts, &(&1 == "art.Article 3(2)")), inspect(ts)
    end

    # 2013 c.29 Sch.37 para.4 on the Vehicle Excise and Registration Act 1994, s.62(1)
    test "definitions inserted \"at the appropriate places\" under a (definitions) caption stay words (2013 c.29 Sch.37 para.4)" do
      fa = Reader.law_ref("UK_ukpga_1994_22", "Vehicle Excise and Registration Act", "s")

      body =
        ~S|<P1 id="regulation-3"><P1para><Text>The Vehicle Excise and Registration Act 1994 is amended as follows.</Text></P1para></P1><P1 id="regulation-4"><P1para><Text>In section 62(1) (definitions), at the appropriate places insert—</Text><BlockAmendment TargetClass="primary" TargetSubClass="unknown" Context="main" Format="default"><P2para><Text>“<Term>armed forces independence payment</Term>” means armed forces independence payment under a scheme,</Text></P2para></BlockAmendment><AppendText>, and</AppendText><BlockAmendment TargetClass="unknown" TargetSubClass="unknown" Context="unknown" Format="default"><P2para><Text>“<Term>personal independence payment</Term>” means personal independence payment under—</Text><P3><Pnumber>a</Pnumber><P3para><Text>the Welfare Reform Act 2012, or</Text></P3para></P3><P3><Pnumber>b</Pnumber><P3para><Text>the corresponding provision having effect in Northern Ireland,</Text></P3para></P3></P2para></BlockAmendment><AppendText>.</AppendText></P1para></P1>|

      rules = Reader.read(doc("UK_ukpga_2013_29", body), "regulation-4", %{}, [fa])

      assert rules != [] and Enum.all?(rules, &(&1.level == :words)),
             inspect(Enum.map(rules, &{&1.level, &1.targets}))
    end

    # SI 2019/270 reg.4(3) on Regulation 788/2014's Article 2
    test "\"In Article 2 (definitions), omit the second subparagraph\" is words, never the Article (SI 2019/270 reg.4(3))" do
      law = Reader.law_ref("UK_eur_2014_788", "Regulation (EU) No 788/2014", "art")

      body =
        ~S|<P1 id="regulation-3"><P1para><Text>Commission Delegated Regulation (EU) No 788/2014 is amended as follows.</Text></P1para></P1><P1 id="regulation-4"><P1para><P2 id="regulation-4-3"><P2para><Text>In Article 2 (definitions), omit the second subparagraph.</Text></P2para></P2></P1para></P1>|

      rules = Reader.read(doc("UK_uksi_2019_270", body), "regulation-4-3", %{}, [law])

      assert rules != [] and Enum.all?(rules, &(&1.level == :words)),
             inspect(Enum.map(rules, &{&1.level, &1.targets}))
    end

    # SI 2021/904 reg.3 on REACH Article 3 (definitions)
    test "numbered definition paragraphs inserted after paragraph 43 are provisions (SI 2021/904 reg.3)" do
      body =
        ~S|<P1 id="regulation-2"><P1para><Text>Regulation (EC) No 1907/2006 of the European Parliament and of the Council concerning the Registration, Evaluation, Authorisation and Restriction of Chemicals is amended as follows.</Text></P1para></P1><P1 id="regulation-3"><P1para><Text>In Article 3 (definitions), after paragraph 43 insert—</Text><BlockAmendment TargetSubClass="unknown" Context="unknown" TargetClass="unknown" Format="double"><P1><Pnumber>44</Pnumber><P1para><Text>relevant medical device: means a medical device within the scope of—</Text><P3><Pnumber>a</Pnumber><P3para><Text>the Medical Devices Regulations 2002;</Text></P3para></P3></P1para></P1><P1><Pnumber>45</Pnumber><P1para><Text>relevant in vitro diagnostic medical device: means a device within the scope of—</Text><P3><Pnumber>a</Pnumber><P3para><Text>the Medical Devices Regulations 2002;</Text></P3para></P3></P1para></P1></BlockAmendment></P1para></P1>|

      rules = Reader.read(doc("UK_uksi_2021_904", body), "regulation-3", %{}, [@reach])
      ts = Enum.flat_map(rules, & &1.targets)
      assert "art.Article 3(45)(a)" in ts, inspect(ts)
      refute "art.Article 3" in ts, inspect(ts)

      assert Enum.all?(rules, &(&1.level == :provision)),
             inspect(Enum.map(rules, &{&1.level, &1.targets}))
    end
  end
end
