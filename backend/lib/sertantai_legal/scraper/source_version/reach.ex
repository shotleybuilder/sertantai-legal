defmodule SertantaiLegal.Scraper.SourceVersion.Reach do
  @moduledoc """
  A stamp's reach by function (stamp reach by function, 2026-12-04): from
  the compiled code of a stamp's modules, the functions its entry modules'
  public functions reach, and a digest of only those. Read from each
  module's debug info as Erlang abstract code, so the compiler has already
  resolved imports, aliases, default arguments, structs and compile-time
  attributes (an attribute's value is inlined in each function reading it).

  Calls are followed within `scope` (the stamp's modules): a remote or
  local call or capture to a literal module and function; a protocol
  function to every implementation in scope. A call whose module is a
  variable but whose function is named (`m.parse(x)`) reaches every
  function of that name and arity in scope; one with neither named
  (`apply(m, f, args)`) falls back to every function in scope, today's
  whole-file digest. Each function is hashed by its abstract code with
  line annotations stripped. Pure.
  """

  @enforce_keys [:functions, :exports]
  defstruct [:functions, :exports]

  @type mfa_t :: {module(), atom(), arity()}
  @type dynamic_call :: {:named, atom(), arity()} | :any
  @type info :: %{code: binary(), calls: [mfa_t], dynamic: [dynamic_call()], values: [module()]}
  @type t :: %__MODULE__{
          functions: %{mfa_t => info()},
          exports: %{module() => [{atom(), arity()}]}
        }
  @type result :: %{reached: [mfa_t], fallback: boolean(), dynamic: [{mfa_t, dynamic_call()}]}

  @doc "The functions of compiled modules (`{module, beam}`), with their code hash and calls."
  @spec index([{module(), binary()}]) :: t()
  def index(beams) do
    modules = Enum.map(beams, fn {mod, bin} -> {mod, forms(mod, bin)} end)

    %__MODULE__{
      functions:
        for({mod, forms} <- modules, {:function, _, name, arity, _} = f <- forms, into: %{}) do
          {{mod, name, arity}, function_info(mod, f)}
        end,
      exports:
        Map.new(modules, fn {mod, forms} ->
          {mod, for({:attribute, _, :export, list} <- forms, fa <- list, do: fa)}
        end)
    }
  end

  defp forms(mod, bin) do
    {:ok, {^mod, [debug_info: {:debug_info_v1, backend, data}]}} =
      :beam_lib.chunks(bin, [:debug_info])

    {:ok, forms} = backend.debug_info(:erlang_v1, mod, data, [])
    forms
  end

  defp function_info(mod, form) do
    stripped = :erl_parse.map_anno(fn _ -> 0 end, form)
    {calls, dynamic, values} = calls(mod, form)

    %{
      code: :crypto.hash(:sha256, :erlang.term_to_binary(stripped, [:deterministic])),
      calls: Enum.uniq(calls),
      dynamic: Enum.uniq(dynamic),
      values: Enum.uniq(values)
    }
  end

  # every call, capture and apply in a function's body, and every app
  # module named as a value: {static, dynamic, values}
  defp calls(mod, form) do
    {_, acc} = walk(form, {[], [], []}, mod)
    acc
  end

  # a call's head is a call, never a value: only its arguments are walked
  defp walk(
         {:call, _, {:remote, _, {:atom, _, :erlang}, {:atom, _, :apply}}, [m, f, args]},
         acc,
         mod
       ),
       do: children(args, add_apply(m, f, args, acc), mod)

  defp walk({:call, _, {:remote, _, {:atom, _, m}, {:atom, _, f}}, args}, acc, mod),
    do: children(args, add({m, f, length(args)}, acc), mod)

  defp walk({:call, _, {:remote, _, m, {:atom, _, f}}, args}, acc, mod),
    do: children([m | args], add_dynamic({:named, f, length(args)}, acc), mod)

  defp walk({:call, _, {:remote, _, _, _}, _} = t, acc, mod),
    do: children(t, add_dynamic(:any, acc), mod)

  defp walk({:call, _, {:atom, _, f}, args}, acc, mod),
    do: children(args, add({mod, f, length(args)}, acc), mod)

  defp walk({:fun, _, {:function, {:atom, _, m}, {:atom, _, f}, {:integer, _, a}}}, acc, _mod),
    do: {nil, add({m, f, a}, acc)}

  defp walk({:fun, _, {:function, f, a}}, acc, mod) when is_atom(f),
    do: {nil, add({mod, f, a}, acc)}

  defp walk({:fun, _, {:function, _, _, _}}, acc, _mod), do: {nil, add_dynamic(:any, acc)}

  # a struct literal's module is its shape, inlined at compile time
  defp walk({field, _, {:atom, _, :__struct__}, {:atom, _, _}}, acc, _mod)
       when field in [:map_field_assoc, :map_field_exact],
       do: {nil, acc}

  # a module named as a value (a callback module, a GenServer): OTP or a
  # library calls it, not our code, so its public functions are reached;
  # its own name (`__MODULE__` in Logger metadata) is not
  defp walk({:atom, _, a}, acc, mod) when a != mod, do: {nil, add_value(a, acc)}
  defp walk(t, acc, mod), do: children(t, acc, mod)

  defp children(t, acc, mod) when is_tuple(t), do: children(Tuple.to_list(t), acc, mod)

  defp children(l, acc, mod) when is_list(l),
    do: {nil, Enum.reduce(l, acc, fn x, a -> elem(walk(x, a, mod), 1) end)}

  defp children(_, acc, _mod), do: {nil, acc}

  defp add_apply({:atom, _, m}, {:atom, _, f}, args, acc) do
    case list_length(args) do
      nil -> add_dynamic({:named, f, :any}, acc)
      n -> add({m, f, n}, acc)
    end
  end

  defp add_apply(_m, {:atom, _, f}, args, acc),
    do: add_dynamic({:named, f, list_length(args) || :any}, acc)

  defp add_apply(_m, _f, _args, acc), do: add_dynamic(:any, acc)

  defp list_length({nil, _}), do: 0

  defp list_length({:cons, _, _, tail}) do
    case list_length(tail) do
      nil -> nil
      n -> n + 1
    end
  end

  defp list_length(_), do: nil

  defp add(mfa, {calls, dyn, vals}), do: {[mfa | calls], dyn, vals}
  defp add_dynamic(d, {calls, dyn, vals}), do: {calls, [d | dyn], vals}

  defp add_value(a, {calls, dyn, vals} = acc) do
    if String.starts_with?(Atom.to_string(a), "Elixir."),
      do: {calls, dyn, [a | vals]},
      else: acc
  end

  # the compiler's own exports: never an entry point (`__info__/1` holds the
  # export list, so it would move with any public function added)
  @generated [{:__info__, 1}, {:module_info, 0}, {:module_info, 1}]

  @doc """
  The functions reached in `index` from the public functions of `entries`,
  following calls within `scope` (modules); `fallback` when a call names
  neither module nor function, then every function in scope is reached.
  """
  @spec reach(t(), [module()], [module()]) :: result()
  def reach(%__MODULE__{} = index, entries, scope) do
    scope = MapSet.new(scope)

    start =
      for m <- entries,
          {f, a} <- Map.get(index.exports, m, []),
          {f, a} not in @generated,
          do: {m, f, a}

    # seen as a plain map: Dialyzer reads a MapSet accumulator as opaque
    {seen, dynamic} = follow(start, %{}, [], index, scope)
    fallback = Enum.any?(dynamic, fn {_, d} -> d == :any end)

    reached =
      if fallback,
        do: for({m, _, _} = mfa <- Map.keys(index.functions), m in scope, do: mfa),
        else: Map.keys(seen)

    %{reached: Enum.sort(reached), fallback: fallback, dynamic: Enum.sort(dynamic)}
  end

  defp follow([], seen, dynamic, _index, _scope), do: {seen, dynamic}

  defp follow([mfa | rest], seen, dynamic, index, scope) do
    info = Map.get(index.functions, mfa)

    if Map.has_key?(seen, mfa) or info == nil or not MapSet.member?(scope, elem(mfa, 0)) do
      follow(rest, seen, dynamic, index, scope)
    else
      {next, dyn} = next(mfa, info, index, scope)

      follow(
        next ++ rest,
        Map.put(seen, mfa, true),
        Enum.map(dyn, &{mfa, &1}) ++ dynamic,
        index,
        scope
      )
    end
  end

  # a protocol's dispatch is followed to its implementations, never
  # counted as dynamic
  defp next({m, f, a} = _mfa, info, index, scope) do
    if protocol?(m, index) do
      {info.calls ++ for(i <- impls(m, index, scope), do: {i, f, a}), []}
    else
      {info.calls ++
         Enum.flat_map(info.dynamic, &named(&1, index, scope)) ++
         Enum.flat_map(info.values, &exports(&1, index)),
       info.dynamic -- named_only(info.dynamic)}
    end
  end

  defp named({:named, f, a}, index, scope),
    do:
      for(
        {m, ^f, ar} = mfa <- Map.keys(index.functions),
        m in scope,
        a == :any or ar == a,
        do: mfa
      )

  defp named(:any, _index, _scope), do: []

  defp exports(m, index),
    do: for({f, a} <- Map.get(index.exports, m, []), {f, a} not in @generated, do: {m, f, a})

  # named dynamic calls are followed by name: only `:any` stays dynamic
  defp named_only(dynamic), do: Enum.filter(dynamic, &match?({:named, _, _}, &1))

  defp protocol?(m, index), do: {:__protocol__, 1} in Map.get(index.exports, m, [])

  defp impls(proto, index, scope) do
    prefix = Atom.to_string(proto) <> "."

    for m <- scope,
        String.starts_with?(Atom.to_string(m), prefix),
        {:__impl__, 1} in Map.get(index.exports, m, []),
        do: m
  end

  @doc """
  The digest of the reached functions' code, with `extra` `{name, content}`
  pairs (data files, lock entries) and the Elixir and OTP versions: 12 hex.
  """
  @spec digest(t(), result(), [{String.t(), binary()}]) :: String.t()
  def digest(%__MODULE__{} = index, %{reached: reached}, extra) do
    functions = for mfa <- reached, do: {inspect(mfa), index.functions[mfa].code}

    toolchain =
      {"toolchain", System.version() <> "/" <> to_string(:erlang.system_info(:otp_release))}

    [toolchain | functions ++ extra]
    |> Enum.sort()
    |> Enum.map(fn {k, v} -> [k, 0, v, 0] end)
    |> then(&:crypto.hash(:sha256, &1))
    |> Base.encode16(case: :lower)
    |> binary_part(0, 12)
  end
end
