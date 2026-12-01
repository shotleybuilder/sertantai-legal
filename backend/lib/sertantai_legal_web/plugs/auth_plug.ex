defmodule SertantaiLegalWeb.AuthPlug do
  @moduledoc """
  JWT validation plug for sertantai-legal.

  Validates EdDSA (Ed25519) Bearer tokens issued by sertantai-auth. The public
  keys are fetched from auth's JWKS endpoint and cached by `JwksClient`,
  keyed by `kid`.

  ## JWT Claims (from sertantai-auth)

      %{
        "sub" => "user?id=<uuid>",     # User identifier (AshAuthentication format)
        "org_id" => "<uuid>",           # Organization ID
        "role" => "owner",              # User role within org
        "iss" => "AshAuthentication v4.12.0",
        "exp" => 1772573910,           # Expiry timestamp
        "iat" => 1771364310,           # Issued at
        "nbf" => 1771364310            # Not before
      }

  ## Conn Assigns

  On success, sets:
  - `conn.assigns.current_user_id` - UUID extracted from sub claim
  - `conn.assigns.organization_id` - Organization UUID from org_id claim
  - `conn.assigns.user_role` - Role string from role claim
  - `conn.assigns.jwt_claims` - Full decoded claims map
  """

  import Plug.Conn

  alias SertantaiLegal.Auth.JwksClient

  @behaviour Plug

  @impl true
  def init(opts), do: opts

  @impl true
  def call(conn, _opts) do
    with {:ok, token} <- extract_token(conn),
         {:ok, claims} <- verify_token(token),
         {:ok, user_id} <- extract_user_id(claims) do
      # Error reports carry the user and org IDs only, never the email.
      Sentry.Context.set_user_context(%{id: user_id})
      Sentry.Context.set_tags_context(%{organization_id: claims["org_id"]})

      conn
      |> assign(:current_user_id, user_id)
      |> assign(:organization_id, claims["org_id"])
      |> assign(:user_role, claims["role"])
      |> assign(:jwt_claims, claims)
    else
      {:error, reason} ->
        conn
        |> put_resp_content_type("application/json")
        |> send_resp(401, Jason.encode!(%{error: "Unauthorized", reason: reason}))
        |> halt()
    end
  end

  defp extract_token(conn) do
    case get_req_header(conn, "authorization") do
      ["Bearer " <> token] -> {:ok, token}
      _ -> {:error, "Missing or invalid Authorization header"}
    end
  end

  # The key is picked by the token's `kid` (auth's contract C4; #213). An
  # unknown kid makes JwksClient refetch once (bounded, single-flight), then
  # fails closed; a bad signature never refetches.
  defp verify_token(token) do
    with {:ok, kid} <- kid(token),
         {:ok, jwk} <- key_for(kid) do
      case JOSE.JWT.verify_strict(jwk, ["EdDSA"], token) do
        {true, %JOSE.JWT{fields: claims}, _jws} -> validate_claims(claims)
        {false, _, _} -> {:error, "Invalid token signature"}
      end
    end
  rescue
    _ -> {:error, "Malformed token"}
  end

  defp kid(token) do
    case JOSE.JWT.peek_protected(token) do
      %JOSE.JWS{fields: %{"kid" => kid}} when is_binary(kid) and kid != "" -> {:ok, kid}
      _ -> {:error, "Token missing kid"}
    end
  end

  defp key_for(kid) do
    case JwksClient.key_for(kid) do
      {:ok, jwk} -> {:ok, jwk}
      {:error, :unknown_kid} -> {:error, "Unknown signing key"}
      {:error, _} -> {:error, "Auth service unavailable (no signing key)"}
    end
  end

  # Auth signs its confirmation and magic-link tokens with the same key and
  # marks them with `act`; no session token carries `purpose` (contract C7,
  # checklist K14). Neither is a session.
  defp validate_claims(claims) do
    now = System.system_time(:second)

    cond do
      Map.has_key?(claims, "act") or Map.has_key?(claims, "purpose") ->
        {:error, "Not a session token"}

      not is_integer(claims["exp"]) ->
        {:error, "Token missing expiry"}

      claims["exp"] < now ->
        {:error, "Token expired"}

      true ->
        {:ok, claims}
    end
  end

  defp extract_user_id(%{"sub" => "user?id=" <> user_id}), do: {:ok, user_id}
  defp extract_user_id(%{"sub" => sub}) when is_binary(sub), do: {:ok, sub}
  defp extract_user_id(_claims), do: {:error, "Token missing sub claim"}
end
