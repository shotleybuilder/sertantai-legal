defmodule SertantaiLegalWeb.AuthPlugTest do
  use SertantaiLegalWeb.ConnCase, async: false

  alias SertantaiLegal.Auth.JwksClient
  alias SertantaiLegalWeb.AuthPlug

  setup :setup_auth

  describe "valid token" do
    test "assigns user_id, org_id, and role from JWT claims", %{conn: conn} do
      conn =
        conn
        |> put_auth_header()
        |> AuthPlug.call([])

      refute conn.halted
      assert conn.assigns.current_user_id == default_user_id()
      assert conn.assigns.organization_id == default_org_id()
      assert conn.assigns.user_role == "owner"
      assert is_map(conn.assigns.jwt_claims)
    end

    test "extracts user_id from AshAuthentication sub format", %{conn: conn} do
      user_id = Ecto.UUID.generate()

      conn =
        conn
        |> put_auth_header(%{"sub" => "user?id=#{user_id}"})
        |> AuthPlug.call([])

      refute conn.halted
      assert conn.assigns.current_user_id == user_id
    end

    test "handles bare UUID in sub claim", %{conn: conn} do
      user_id = Ecto.UUID.generate()

      conn =
        conn
        |> put_auth_header(%{"sub" => user_id})
        |> AuthPlug.call([])

      refute conn.halted
      assert conn.assigns.current_user_id == user_id
    end

    test "passes custom org_id through", %{conn: conn} do
      org_id = Ecto.UUID.generate()

      conn =
        conn
        |> put_auth_header(%{"org_id" => org_id})
        |> AuthPlug.call([])

      refute conn.halted
      assert conn.assigns.organization_id == org_id
    end

    test "passes role through", %{conn: conn} do
      conn =
        conn
        |> put_auth_header(%{"role" => "member"})
        |> AuthPlug.call([])

      refute conn.halted
      assert conn.assigns.user_role == "member"
    end
  end

  describe "missing authorization header" do
    test "returns 401", %{conn: conn} do
      conn = AuthPlug.call(conn, [])

      assert conn.halted
      assert conn.status == 401
      body = Jason.decode!(conn.resp_body)
      assert body["error"] == "Unauthorized"
      assert body["reason"] =~ "Authorization header"
    end
  end

  describe "invalid token format" do
    test "returns 401 for non-Bearer scheme", %{conn: conn} do
      conn =
        conn
        |> put_req_header("authorization", "Basic dXNlcjpwYXNz")
        |> AuthPlug.call([])

      assert conn.halted
      assert conn.status == 401
    end

    test "returns 401 for malformed JWT", %{conn: conn} do
      conn =
        conn
        |> put_req_header("authorization", "Bearer not.a.jwt")
        |> AuthPlug.call([])

      assert conn.halted
      assert conn.status == 401
      body = Jason.decode!(conn.resp_body)
      assert body["reason"] =~ "Malformed" or body["reason"] =~ "Invalid"
    end

    test "returns 401 for empty Bearer token", %{conn: conn} do
      conn =
        conn
        |> put_req_header("authorization", "Bearer ")
        |> AuthPlug.call([])

      assert conn.halted
      assert conn.status == 401
    end
  end

  describe "expired token" do
    test "returns 401", %{conn: conn} do
      token = build_expired_token()

      conn =
        conn
        |> put_req_header("authorization", "Bearer #{token}")
        |> AuthPlug.call([])

      assert conn.halted
      assert conn.status == 401
      body = Jason.decode!(conn.resp_body)
      assert body["reason"] =~ "expired"
    end
  end

  describe "the key and algorithm (checklist K5–K7, #213)" do
    defp sign_with(jwk, header, claims) do
      {_, token} = jwk |> JOSE.JWT.sign(header, claims) |> JOSE.JWS.compact()
      token
    end

    defp session_claims do
      %{
        "sub" => "user?id=#{Ecto.UUID.generate()}",
        "iss" => "AshAuthentication v4.12.0",
        "exp" => System.system_time(:second) + 600,
        "org_id" => Ecto.UUID.generate()
      }
    end

    defp held_kid, do: JwksClient.kid_for(test_public_key())

    defp reason(conn), do: Jason.decode!(conn.resp_body)["reason"]

    test "a token with no kid is refused", %{conn: conn} do
      conn = call(conn, sign_with(test_private_key(), %{"alg" => "EdDSA"}, session_claims()))
      assert conn.status == 401
      assert reason(conn) == "Token missing kid"
    end

    test "a token with an empty kid is refused", %{conn: conn} do
      header = %{"alg" => "EdDSA", "kid" => ""}
      assert call(conn, sign_with(test_private_key(), header, session_claims())).status == 401
    end

    test "alg none is refused", %{conn: conn} do
      header =
        Base.url_encode64(Jason.encode!(%{"alg" => "none", "kid" => held_kid()}), padding: false)

      payload = Base.url_encode64(Jason.encode!(session_claims()), padding: false)

      assert call(conn, header <> "." <> payload <> ".").status == 401
    end

    test "HS256 is refused", %{conn: conn} do
      hmac = JOSE.JWK.from_oct("a shared secret of thirty-two bytes!")
      header = %{"alg" => "HS256", "kid" => held_kid()}

      assert call(conn, sign_with(hmac, header, session_claims())).status == 401
    end

    test "a held kid signed by another key is refused, with no refetch", %{conn: conn} do
      other = JOSE.JWK.generate_key({:okp, :Ed25519})
      header = %{"alg" => "EdDSA", "kid" => held_kid()}

      conn = call(conn, sign_with(other, header, session_claims()))
      assert conn.status == 401
      assert reason(conn) == "Invalid token signature"
      assert :sys.get_state(JwksClient).last_fetch == nil
    end

    test "an unknown kid is refused (fails closed)", %{conn: conn} do
      other = JOSE.JWK.generate_key({:okp, :Ed25519})
      header = %{"alg" => "EdDSA", "kid" => JwksClient.kid_for(other)}

      conn = call(conn, sign_with(other, header, session_claims()))
      assert conn.status == 401
      assert reason(conn) == "Unknown signing key"
    end

    test "after a rotation, a token signed by either held key passes", %{conn: conn} do
      other = JOSE.JWK.generate_key({:okp, :Ed25519})

      :ok =
        JwksClient.set_test_keys(%{
          held_kid() => test_public_key(),
          JwksClient.kid_for(other) => JOSE.JWK.to_public(other)
        })

      on_exit(fn -> JwksClient.set_test_key(test_public_key()) end)

      old =
        sign_with(test_private_key(), %{"alg" => "EdDSA", "kid" => held_kid()}, session_claims())

      new =
        sign_with(
          other,
          %{"alg" => "EdDSA", "kid" => JwksClient.kid_for(other)},
          session_claims()
        )

      refute call(conn, old).halted
      refute call(build_conn(), new).halted
    end
  end

  describe "the claims (checklist K14)" do
    test "a purpose claim is not a session", %{conn: conn} do
      conn = call(conn, build_token(%{"purpose" => "confirm"}))
      assert conn.status == 401
      assert Jason.decode!(conn.resp_body)["reason"] == "Not a session token"
    end

    test "an act claim (confirmation or magic link) is not a session", %{conn: conn} do
      conn = call(conn, build_token(%{"act" => "confirm"}))
      assert conn.status == 401
      assert Jason.decode!(conn.resp_body)["reason"] == "Not a session token"
    end
  end

  defp call(conn, token) do
    conn
    |> put_req_header("authorization", "Bearer #{token}")
    |> AuthPlug.call([])
  end

  describe "missing claims" do
    test "returns 401 when sub is missing", %{conn: conn} do
      token = build_token(%{"sub" => nil})

      conn =
        conn
        |> put_req_header("authorization", "Bearer #{token}")
        |> AuthPlug.call([])

      assert conn.halted
      assert conn.status == 401
      body = Jason.decode!(conn.resp_body)
      assert body["reason"] =~ "sub"
    end

    test "returns 401 when exp is missing", %{conn: conn} do
      token = build_token(%{"exp" => nil})

      conn =
        conn
        |> put_req_header("authorization", "Bearer #{token}")
        |> AuthPlug.call([])

      assert conn.halted
      assert conn.status == 401
      body = Jason.decode!(conn.resp_body)
      assert body["reason"] =~ "expiry"
    end
  end

  describe "integration with router" do
    test "public UK LRT endpoint works without auth", %{conn: conn} do
      conn = get(conn, "/api/laws")
      assert conn.status == 200
    end

    test "health endpoint works without auth", %{conn: conn} do
      conn = get(conn, "/health")
      assert conn.status == 200
    end

    test "JWT endpoint returns 401 without auth", %{conn: conn} do
      conn =
        conn
        |> put_req_header("content-type", "application/json")
        |> patch("/api/laws/#{Ecto.UUID.generate()}", Jason.encode!(%{}))

      assert conn.status == 401
    end

    test "admin endpoint returns 401 without session", %{conn: conn} do
      conn = get(conn, "/api/sessions")
      assert conn.status == 401
    end

    test "protected endpoint works with valid auth", %{conn: conn} do
      # uk-lrt write routes still use JWT auth
      conn =
        conn
        |> put_auth_header()
        |> put_req_header("content-type", "application/json")
        |> patch("/api/laws/#{Ecto.UUID.generate()}", Jason.encode!(%{}))

      # 404/422/400 means JWT auth passed (resource not found)
      assert conn.status in [400, 404, 422]
    end
  end
end
