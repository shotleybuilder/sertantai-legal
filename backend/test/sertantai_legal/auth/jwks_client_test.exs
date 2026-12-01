defmodule SertantaiLegal.Auth.JwksClientTest do
  @moduledoc """
  The JWKS cache (auth's contract C4 and C5; checklist K7–K9, K37): keys by
  kid, one bounded refetch on a miss, failures keep the keys held, one timer.
  Each test runs its own instance against its own `Req.Test` stub, so the app's
  cache is untouched. Ported from sertantai-sif (04255fd), itself from
  sertantai-enforcement (#213).
  """
  # Not async: one case clears the app's auth_url.
  use ExUnit.Case, async: false

  alias SertantaiLegal.Auth.JwksClient

  setup context do
    stub = :"jwks_stub_#{context.test}"
    name = :"jwks_client_#{context.test}"

    pid =
      start_supervised!(
        {JwksClient, name: name, auth_url: "http://auth.test", req_plug: {Req.Test, stub}}
      )

    # The owner must hold a stub before it can allow another process to use it.
    Req.Test.stub(stub, fn conn -> Plug.Conn.send_resp(conn, 500, "") end)
    Req.Test.allow(stub, self(), pid)

    %{
      stub: stub,
      client: name,
      key: JOSE.JWK.generate_key({:okp, :Ed25519}),
      other: JOSE.JWK.generate_key({:okp, :Ed25519})
    }
  end

  defp jwk_map(jwk) do
    {_, map} = jwk |> JOSE.JWK.to_public() |> JOSE.JWK.to_map()
    Map.merge(map, %{"kid" => JwksClient.kid_for(jwk), "use" => "sig"})
  end

  # Serves the given keys and reports each fetch to the test.
  defp serve(stub, keys) do
    test = self()

    Req.Test.stub(stub, fn conn ->
      send(test, :fetched)
      Req.Test.json(conn, %{"keys" => Enum.map(keys, &jwk_map/1)})
    end)
  end

  defp fail(stub) do
    test = self()

    Req.Test.stub(stub, fn conn ->
      send(test, :fetched)
      Plug.Conn.send_resp(conn, 503, "down")
    end)
  end

  defp hold(client, key), do: :ok = JwksClient.set_test_key(JOSE.JWK.to_public(key), client)

  test "a kid it holds is served with no fetch", %{stub: stub, client: client, key: key} do
    serve(stub, [key])
    hold(client, key)

    assert {:ok, _jwk} = JwksClient.key_for(JwksClient.kid_for(key), client)
    refute_received :fetched
  end

  test "two held keys are each served by their kid", %{client: client, key: key, other: other} do
    :ok =
      JwksClient.set_test_keys(
        %{
          JwksClient.kid_for(key) => JOSE.JWK.to_public(key),
          JwksClient.kid_for(other) => JOSE.JWK.to_public(other)
        },
        client
      )

    assert {:ok, a} = JwksClient.key_for(JwksClient.kid_for(key), client)
    assert {:ok, b} = JwksClient.key_for(JwksClient.kid_for(other), client)
    assert JwksClient.kid_for(a) == JwksClient.kid_for(key)
    assert JwksClient.kid_for(b) == JwksClient.kid_for(other)
  end

  test "rotation: a new kid is fetched once and found", %{
    stub: stub,
    client: client,
    key: key,
    other: other
  } do
    serve(stub, [key, other])
    hold(client, key)

    assert {:ok, _jwk} = JwksClient.key_for(JwksClient.kid_for(other), client)
    assert_received :fetched
    refute_received :fetched

    assert JwksClient.kids(client) ==
             Enum.sort([JwksClient.kid_for(key), JwksClient.kid_for(other)])
  end

  test "an unknown kid fetches once, then fails closed; a second within 60 s fetches nothing",
       %{stub: stub, client: client, key: key} do
    serve(stub, [key])

    assert {:error, :unknown_kid} = JwksClient.key_for("nope0001", client)
    assert_received :fetched

    assert {:error, :unknown_kid} = JwksClient.key_for("nope0002", client)
    refute_received :fetched
  end

  test "a flood of unknown kids fetches once", %{stub: stub, client: client, key: key} do
    serve(stub, [key])

    for n <- 1..50, do: {:error, :unknown_kid} = JwksClient.key_for("flood#{n}", client)

    assert_received :fetched
    refute_received :fetched
  end

  test "with no keys and auth unreachable, lookups fail (closed)", %{
    stub: stub,
    client: client,
    key: key
  } do
    fail(stub)

    assert {:error, :no_keys} = JwksClient.key_for(JwksClient.kid_for(key), client)
    assert_received :fetched
  end

  test "a failed refetch keeps the keys held", %{stub: stub, client: client, key: key} do
    fail(stub)
    hold(client, key)

    assert {:error, :unknown_kid} = JwksClient.key_for("nope0001", client)
    assert_received :fetched
    assert {:ok, _jwk} = JwksClient.key_for(JwksClient.kid_for(key), client)
  end

  test "only Ed25519 signing keys with a kid are kept", %{
    stub: stub,
    client: client,
    key: key,
    other: other
  } do
    Req.Test.stub(stub, fn conn ->
      Req.Test.json(conn, %{
        "keys" => [
          %{"kty" => "RSA", "kid" => "rsa00001", "n" => "x", "e" => "AQAB"},
          Map.delete(jwk_map(other), "kid"),
          jwk_map(key)
        ]
      })
    end)

    assert {:ok, _jwk} = JwksClient.key_for(JwksClient.kid_for(key), client)
    assert JwksClient.kids(client) == [JwksClient.kid_for(key)]
  end

  test "a refresh leaves exactly one timer", %{stub: stub, client: client, key: key} do
    serve(stub, [key])

    :ok = JwksClient.refresh(client)
    first = :sys.get_state(client).timer
    :ok = JwksClient.refresh(client)
    second = :sys.get_state(client).timer

    assert first != second
    assert Process.read_timer(first) == false
    assert is_integer(Process.read_timer(second))
  end

  test "a held kid is served while a slow fetch is in flight", %{
    stub: stub,
    client: client,
    key: key
  } do
    hold(client, key)

    Req.Test.stub(stub, fn conn ->
      Process.sleep(1_000)
      Plug.Conn.send_resp(conn, 503, "slow")
    end)

    refreshing = Task.async(fn -> JwksClient.refresh(client) end)
    Process.sleep(50)

    {micros, result} = :timer.tc(fn -> JwksClient.key_for(JwksClient.kid_for(key), client) end)
    assert {:ok, _jwk} = result
    assert micros < 200_000

    Task.await(refreshing)
  end

  test "the kid is sertantai-auth's KeyManager.key_id/1", %{key: key} do
    {_, %{"x" => x}} = key |> JOSE.JWK.to_public() |> JOSE.JWK.to_map()

    expected =
      :crypto.hash(:sha256, x) |> Base.url_encode64(padding: false) |> String.slice(0, 8)

    assert JwksClient.kid_for(key) == expected
  end

  describe "legal's own cases" do
    test "in test mode a started cache makes no fetch" do
      stub = :jwks_stub_boot
      test = self()

      Req.Test.stub(stub, fn conn ->
        send(test, :fetched)
        Plug.Conn.send_resp(conn, 500, "")
      end)

      start_supervised!(
        {JwksClient,
         name: :jwks_client_boot, auth_url: "http://auth.test", req_plug: {Req.Test, stub}},
        id: :boot
      )

      assert JwksClient.kids(:jwks_client_boot) == []
      refute_received :fetched
    end

    test "with no auth_url (admin-only mode) a lookup fails closed and nothing is fetched" do
      previous = Application.get_env(:sertantai_legal, :auth_url)
      Application.delete_env(:sertantai_legal, :auth_url)
      on_exit(fn -> Application.put_env(:sertantai_legal, :auth_url, previous) end)

      start_supervised!({JwksClient, name: :jwks_client_no_url}, id: :no_url)

      assert {:error, :no_keys} = JwksClient.key_for("abcd1234", :jwks_client_no_url)
    end
  end
end
