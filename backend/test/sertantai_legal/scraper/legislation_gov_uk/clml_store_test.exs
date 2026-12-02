defmodule SertantaiLegal.Scraper.LegislationGovUk.ClmlStoreTest do
  use ExUnit.Case, async: true

  alias SertantaiLegal.Scraper.LegislationGovUk.ClmlStore

  @xml """
  <Legislation><ukm:Metadata><dc:title>X</dc:title><dct:valid>2024-03-01</dct:valid></ukm:Metadata></Legislation>
  """

  setup do
    root = Path.join(System.tmp_dir!(), "clml_store_test_#{System.unique_integer([:positive])}")
    on_exit(fn -> File.rm_rf!(root) end)
    {:ok, root: root}
  end

  describe "cacheable?/1" do
    test "legislation documents: body, fragments, introduction, contents" do
      for path <- [
            "/uksi/1992/3004/body/data.xml",
            "/uksi/1992/3004/regulation/2/data.xml",
            "/ukpga/2006/46/part/15/data.xml",
            "/uksi/1992/3004/introduction/data.xml",
            "/uksi/1992/3004/made/introduction/data.xml",
            "/eudr/2000/54/article/8/data.xml"
          ] do
        assert ClmlStore.cacheable?(path), path
      end
    end

    test "changes-affected feed pages (LR-03: effects are measured offline)" do
      assert ClmlStore.cacheable?(
               "/changes/affected/ukpga/1965/56/data.feed?results-count=5000&page=1"
             )

      assert ClmlStore.cacheable?(
               "/changes/affected/uksi/2024/1/data.feed?results-count=5000&page=2"
             )
    end

    test "not other changes lists, new-legislation lists, search or non-XML" do
      for path <- [
            "/changes/affecting/ukpga/1965/56/data.feed",
            "/new/all/2024-01-15",
            "/search?title=x",
            "/uksi/1992/3004/data.rdf",
            "/uksi/1992/3004/data.pdf"
          ] do
        refute ClmlStore.cacheable?(path), path
      end
    end
  end

  describe "put/get" do
    test "a stored document comes back with its dct:valid and fetch time", %{root: root} do
      path = "/uksi/1992/3004/regulation/2/data.xml"
      :ok = ClmlStore.put(path, @xml, root: root)

      assert {:ok, @xml, meta} = ClmlStore.get(path, root: root)
      assert meta.dct_valid == ~D[2024-03-01]
      assert %DateTime{} = meta.fetched_at
      assert File.exists?(Path.join(root, "uksi/1992/3004/regulation/2/data.xml.gz"))
    end

    test "a 404 is stored as a marker", %{root: root} do
      path = "/uksi/1992/3004/rule/2/data.xml"
      :ok = ClmlStore.put_missing(path, root: root)

      assert {:missing, %{dct_valid: nil}} = ClmlStore.get(path, root: root)
    end

    test "a feed page is stored under a clean name, page by page", %{root: root} do
      path = "/changes/affected/ukpga/1990/43/data.feed?results-count=5000&page=2"
      :ok = ClmlStore.put(path, "<feed/>", root: root)

      assert {:ok, "<feed/>", %{dct_valid: nil}} = ClmlStore.get(path, root: root)
      assert File.exists?(Path.join(root, "changes/affected/ukpga/1990/43/data.feed.page-2.gz"))
    end

    test "nothing stored", %{root: root} do
      assert ClmlStore.get("/uksi/1992/3004/body/data.xml", root: root) == :none
    end

    test "a re-put replaces the stored copy (a 404 marker too)", %{root: root} do
      path = "/uksi/2020/1/body/data.xml"
      :ok = ClmlStore.put_missing(path, root: root)
      :ok = ClmlStore.put(path, @xml, root: root)

      assert {:ok, @xml, _} = ClmlStore.get(path, root: root)
    end
  end

  describe "fresh?/2 (#201: no clock)" do
    defp meta(valid, stamp \\ nil),
      do: %{dct_valid: valid, register_valid: stamp, fetched_at: ~U[2020-01-01 00:00:00Z]}

    test "fresh when the stored dct:valid, or the register's date stamped at fetch, is at least the law's" do
      assert ClmlStore.fresh?(meta(~D[2024-03-01]), ~D[2024-03-01])
      assert ClmlStore.fresh?(meta(~D[2024-03-01]), ~D[2023-12-31])
      refute ClmlStore.fresh?(meta(~D[2024-03-01]), ~D[2024-06-01])
      assert ClmlStore.fresh?(meta(nil, ~D[2024-06-01]), ~D[2024-06-01])
      refute ClmlStore.fresh?(meta(nil), ~D[2024-06-01])
    end

    test "a law with no known date (not in the register): fresh however old" do
      assert ClmlStore.fresh?(meta(nil), nil)
    end
  end

  describe "the register's date stamped (#201)" do
    test "put/3 stamps register_valid; stamp/3 adds it, keeping fetched_at", %{root: root} do
      path = "/uksi/2010/1/body/data.xml"
      :ok = ClmlStore.put(path, @xml, root: root, register_valid: ~D[2024-05-01])
      assert {:ok, _, %{register_valid: ~D[2024-05-01]}} = ClmlStore.get(path, root: root)

      other = "/uksi/2010/2/body/data.xml"
      :ok = ClmlStore.put(other, @xml, root: root)
      {:ok, _, %{register_valid: nil, fetched_at: at}} = ClmlStore.get(other, root: root)
      :ok = ClmlStore.stamp(other, ~D[2024-05-01], root: root)

      assert {:ok, _, %{register_valid: ~D[2024-05-01], fetched_at: ^at}} =
               ClmlStore.get(other, root: root)
    end
  end

  describe "dct_valid/1" do
    test "the latest <dct:valid> in a document, or nil" do
      assert ClmlStore.dct_valid(@xml) == ~D[2024-03-01]
      assert ClmlStore.dct_valid("<Legislation/>") == nil
    end
  end

  describe "a law's text (CV-S05 F)" do
    defp doc(root, path, xml), do: :ok = ClmlStore.put(path, xml, root: root)

    test "the body and the Schedules, never a fragment beside them", %{root: root} do
      doc(root, "/ukpga/2007/15/section/44/data.xml", "<s44/>")
      doc(root, "/ukpga/2007/15/schedule/7/data.xml", "<sch7/>")
      doc(root, "/ukpga/2007/15/made/introduction/data.xml", "<intro/>")
      assert ClmlStore.law_docs("UK_ukpga_2007_15", root: root) == ["<s44/>", "<sch7/>"]

      doc(root, "/ukpga/2007/15/body/data.xml", "<body/>")
      assert ClmlStore.law_docs("UK_ukpga_2007_15", root: root) == ["<body/>", "<sch7/>"]
      refute File.exists?(Path.join(root, "ukpga/2007/15/section"))

      doc(root, "/ukpga/2007/15/schedules/data.xml", "<schedules/>")
      assert ClmlStore.law_docs("UK_ukpga_2007_15", root: root) == ["<body/>", "<schedules/>"]
      refute File.exists?(Path.join(root, "ukpga/2007/15/schedule"))
    end

    test "a law not held has no text", %{root: root} do
      assert ClmlStore.law_files("UK_ukpga_2007_15", root: root) == []
    end

    test "remove_fragments/3 removes every fragment folder", %{root: root} do
      doc(root, "/ukpga/1999/29/part/VIII/data.xml", "<p/>")
      doc(root, "/ukpga/1999/29/body/data.xml", "<body/>")
      doc(root, "/ukpga/1999/29/schedule/2/data.xml", "<s/>")

      assert [_] = ClmlStore.remove_fragments("ukpga/1999/29", ["schedule"], root: root)
      assert ClmlStore.remove_fragments("ukpga/1999/29", ["schedule", "part"], root: root) == []
      assert ClmlStore.law_docs("UK_ukpga_1999_29", root: root) == ["<body/>"]
    end
  end
end
