defmodule SertantaiLegal.Scraper.SourceVersion.ReachTest do
  @moduledoc """
  `SourceVersion.Reach` (stamp reach by function, 2026-12-04): a stamp's
  digest covers only the functions its entry modules' public functions
  reach, read from the compiled code. Each case compiles small modules
  twice, before and after an edit, and compares the digests.
  """
  use ExUnit.Case, async: false

  alias SertantaiLegal.Scraper.SourceVersion.Reach

  setup do
    opts = Code.compiler_options()
    # debug info is what Reach reads; a test's compiled string has none by default
    Code.compiler_options(ignore_module_conflict: true, debug_info: true)

    on_exit(fn ->
      Code.compiler_options(
        ignore_module_conflict: opts[:ignore_module_conflict],
        debug_info: opts[:debug_info]
      )
    end)
  end

  # the digest of the modules in `source`, reached from `entries`
  defp digest(source, entries) do
    beams = for {mod, bin} <- Code.compile_string(source), do: {mod, bin}
    scope = Enum.map(beams, &elem(&1, 0))
    index = Reach.index(beams)
    Reach.digest(index, Reach.reach(index, entries, scope), [])
  end

  defp reached(source, entries) do
    beams = for {mod, bin} <- Code.compile_string(source), do: {mod, bin}
    index = Reach.index(beams)
    Reach.reach(index, entries, Enum.map(beams, &elem(&1, 0)))
  end

  @base """
  defmodule ReachT.A do
    @caption ~r/\\(x\\)/
    def entry(x), do: helper(x) <> ReachT.B.used(x)
    defp helper(x), do: String.replace(x, @caption, "")
    def unreached(x), do: x <> "!"
  end
  defmodule ReachT.B do
    def used(x), do: x
    def counts, do: 1
  end
  """

  describe "unchanged" do
    test "a new unreached function" do
      after_ = String.replace(@base, "def counts, do: 1", "def counts, do: 1\n  def more, do: 2")
      assert digest(after_, [ReachT.A]) == digest(@base, [ReachT.A])
    end

    test "an edited unreached function in another module (Store.counts/0's case)" do
      after_ = String.replace(@base, "def counts, do: 1", "def counts, do: 2")
      assert digest(after_, [ReachT.A]) == digest(@base, [ReachT.A])
    end

    test "a doc, spec or comment edit" do
      after_ =
        String.replace(
          @base,
          "def used(x), do: x",
          "@doc \"used\"\n  @spec used(String.t()) :: String.t()\n  # a comment\n  def used(x), do: x"
        )

      assert digest(after_, [ReachT.A]) == digest(@base, [ReachT.A])
    end
  end

  describe "changed" do
    test "a reached body" do
      after_ = String.replace(@base, "def used(x), do: x", "def used(x), do: x <> \"\"")
      refute digest(after_, [ReachT.A]) == digest(@base, [ReachT.A])
    end

    test "a module attribute a reached function reads (a regex)" do
      after_ = String.replace(@base, ~S"\(x\)", ~S"\(y\)")
      refute after_ == @base
      refute digest(after_, [ReachT.A]) == digest(@base, [ReachT.A])
    end

    test "a function reached only by a capture" do
      src = fn v ->
        """
        defmodule ReachT.Cap do
          def entry(xs), do: Enum.map(xs, &ReachT.CapB.f/1)
        end
        defmodule ReachT.CapB do
          def f(x), do: x + #{v}
        end
        """
      end

      refute digest(src.(1), [ReachT.Cap]) == digest(src.(2), [ReachT.Cap])
    end

    test "an imported function" do
      src = fn v ->
        """
        defmodule ReachT.ImpB do
          def g(x), do: x * #{v}
        end
        defmodule ReachT.Imp do
          import ReachT.ImpB
          def entry(x), do: g(x)
        end
        """
      end

      refute digest(src.(1), [ReachT.Imp]) == digest(src.(2), [ReachT.Imp])
    end

    test "a function with a default argument" do
      src = fn v ->
        """
        defmodule ReachT.Def do
          def entry(x), do: d(x)
          defp d(x, y \\\\ #{v}), do: x + y
        end
        """
      end

      refute digest(src.(1), [ReachT.Def]) == digest(src.(2), [ReachT.Def])
    end

    test "a compile-time attribute computed from another module" do
      src = fn v ->
        """
        defmodule ReachT.CtB do
          def list, do: [#{v}]
        end
        defmodule ReachT.Ct do
          @list ReachT.CtB.list()
          def entry(x), do: x in @list
        end
        """
      end

      refute digest(src.(1), [ReachT.Ct]) == digest(src.(2), [ReachT.Ct])
    end

    test "a protocol implementation" do
      src = fn v ->
        """
        defprotocol ReachT.Proto do
          def size(x)
        end
        defimpl ReachT.Proto, for: Integer do
          def size(x), do: x + #{v}
        end
        defmodule ReachT.User do
          def entry(x), do: ReachT.Proto.size(x)
        end
        """
      end

      refute digest(src.(1), [ReachT.User]) == digest(src.(2), [ReachT.User])
      assert {ReachT.Proto.Integer, :size, 1} in reached(src.(1), [ReachT.User]).reached
    end
  end

  describe "a module named as a value" do
    test "reaches its public functions (a callback module: OTP calls it, not our code)" do
      src = fn v ->
        """
        defmodule ReachT.Srv do
          def init(x), do: {:ok, x + #{v}}
        end
        defmodule ReachT.Start do
          def entry, do: GenServer.start_link(ReachT.Srv, 1)
        end
        """
      end

      assert {ReachT.Srv, :init, 1} in reached(src.(1), [ReachT.Start]).reached
      refute digest(src.(1), [ReachT.Start]) == digest(src.(2), [ReachT.Start])
    end

    test "a struct literal or the module's own name is not such a value" do
      src = """
      defmodule ReachT.S do
        defstruct [:a]
        def other, do: 1
      end
      defmodule ReachT.SUser do
        require Logger
        def entry, do: %ReachT.S{a: 1}
        def log, do: Logger.debug("x")
        def own, do: 2
      end
      """

      r = reached(src, [ReachT.SUser]).reached
      refute {ReachT.S, :other, 0} in r
    end
  end

  describe "dynamic calls" do
    test "a variable module and function falls back to every function in scope" do
      src = fn v ->
        """
        defmodule ReachT.Dyn do
          def entry(m, f), do: apply(m, f, [1])
        end
        defmodule ReachT.DynB do
          def other, do: #{v}
        end
        """
      end

      r = reached(src.(1), [ReachT.Dyn])
      assert r.fallback
      refute digest(src.(1), [ReachT.Dyn]) == digest(src.(2), [ReachT.Dyn])
    end

    test "a variable module with a named function reaches only that name and arity" do
      src = fn v, w ->
        """
        defmodule ReachT.DynN do
          def entry(m), do: m.parse(1)
        end
        defmodule ReachT.DynN1 do
          def parse(x), do: x + #{v}
          def other, do: #{w}
        end
        """
      end

      r = reached(src.(1, 1), [ReachT.DynN])
      refute r.fallback
      assert {ReachT.DynN1, :parse, 1} in r.reached
      assert digest(src.(1, 1), [ReachT.DynN]) == digest(src.(1, 2), [ReachT.DynN])
      refute digest(src.(1, 1), [ReachT.DynN]) == digest(src.(2, 1), [ReachT.DynN])
    end
  end

  test "reached lists the functions, and names the dynamic calls behind a fallback" do
    r = reached(@base, [ReachT.A])
    assert {ReachT.A, :entry, 1} in r.reached
    assert {ReachT.A, :helper, 1} in r.reached
    assert {ReachT.B, :used, 1} in r.reached
    refute {ReachT.B, :counts, 0} in r.reached
    # an entry module's public functions are all entry points
    assert {ReachT.A, :unreached, 1} in r.reached
    refute {ReachT.A, :__info__, 1} in r.reached
    refute r.fallback
    assert r.dynamic == []
  end
end
