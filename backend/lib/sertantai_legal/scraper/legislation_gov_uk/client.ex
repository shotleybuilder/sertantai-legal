defmodule SertantaiLegal.Scraper.LegislationGovUk.Client do
  @moduledoc """
  HTTP client for fetching data from legislation.gov.uk using Req.

  Ported from Legl.Services.LegislationGovUk.ClientAmdTbl

  ## Rate Limiting

  To avoid being blacklisted, requests are rate-limited with a configurable delay
  between calls (default: 2 seconds). The delay can be configured via:

      config :sertantai_legal, :scraper_request_delay_ms, 2000

  In test mode, the delay is disabled.

  ## Testing

  In test environment, the client uses Req.Test for mocking.
  Use `Req.Test.stub/2` to set up expected responses.
  """

  alias SertantaiLegal.Scraper.LegislationGovUk.ClmlStore

  @endpoint "https://www.legislation.gov.uk"
  @default_delay_ms 2000

  @doc """
  Fetch HTML content from legislation.gov.uk.

  ## Parameters
  - path: URL path (e.g., "/new/all/2024-01-15")

  ## Returns
  - `{:ok, body}` - HTML content as string
  - `{:error, code, message}` - Error with HTTP status code and message
  """
  @spec fetch_html(String.t()) :: {:ok, String.t()} | {:error, integer(), String.t()}
  def fetch_html(path) do
    rate_limit_delay()
    url = @endpoint <> path

    case Req.get(url, req_options()) do
      {:ok, %Req.Response{status: 200, body: body}} ->
        {:ok, body}

      {:ok, %Req.Response{status: 301, headers: headers}} ->
        handle_redirect(headers)

      {:ok, %Req.Response{status: 307, headers: headers}} ->
        handle_redirect(headers)

      {:ok, %Req.Response{status: 404}} ->
        {:error, 404, "Not found: #{path}"}

      {:ok, %Req.Response{status: status}} ->
        {:error, status, "Unexpected status #{status} for #{path}"}

      {:error, exception} ->
        {:error, 0, "Request failed: #{inspect(exception)}"}
    end
  end

  @doc """
  Fetch XML content from legislation.gov.uk, through the local CLML store
  (#175, `ClmlStore`) for legislation documents.

  ## Parameters
  - path: URL path (e.g., "/uksi/2024/123/data.xml")
  - opts:
    - `:store` — `:write` (default: fetch live, store the result),
      `:prefer` (use a fresh stored copy, else fetch and store),
      `:only` (never fetch: a stored copy, fresh or not, or an error),
      `:refresh` (fetch live even when a fresh copy is stored)
    - `:law_valid` — the law's latest known `dct:valid` (`md_dct_valid_date`)
      for the freshness check; nil falls back to the store's age limit
    - `:root` — store directory (tests)

  ## Returns
  - `{:ok, body}` - XML content as string
  - `{:ok, :html, body}` - HTML content when XML expected (never stored)
  - `{:error, code, message}` - Error with HTTP status code and message
  """
  @spec fetch_xml(String.t(), keyword()) ::
          {:ok, String.t()} | {:ok, :html, String.t()} | {:error, integer(), String.t()}
  def fetch_xml(path, opts \\ []) do
    mode = Keyword.get(opts, :store, :write)
    store_opts = Keyword.take(opts, [:root])

    if ClmlStore.cacheable?(path),
      do: fetch_xml_stored(path, mode, Keyword.get(opts, :law_valid), store_opts),
      else: fetch_xml_live(path)
  end

  defp fetch_xml_stored(path, mode, law_valid, store_opts) do
    stored = if mode in [:prefer, :only], do: ClmlStore.get(path, store_opts), else: :none

    case {mode, stored} do
      {:only, {:ok, body, _meta}} ->
        {:ok, body}

      {:only, {:missing, _meta}} ->
        {:error, 404, "Not found (local store): #{path}"}

      {:only, :none} ->
        {:error, 0, "not in local store: #{path}"}

      {:prefer, {:ok, body, meta}} ->
        if ClmlStore.fresh?(meta, law_valid),
          do: {:ok, body},
          else: fetch_and_store(path, stamped(store_opts, law_valid))

      {:prefer, {:missing, meta}} ->
        if ClmlStore.fresh?(meta, law_valid),
          do: {:error, 404, "Not found (local store): #{path}"},
          else: fetch_and_store(path, stamped(store_opts, law_valid))

      _ ->
        fetch_and_store(path, stamped(store_opts, law_valid))
    end
  end

  # the register's validity date known at fetch, stamped on the copy (#201)
  defp stamped(store_opts, nil), do: store_opts
  defp stamped(store_opts, law_valid), do: Keyword.put(store_opts, :register_valid, law_valid)

  defp fetch_and_store(path, store_opts) do
    result = fetch_xml_live(path)

    case result do
      {:ok, body} when is_binary(body) -> ClmlStore.put(path, body, store_opts)
      {:error, 404, _} -> ClmlStore.put_missing(path, store_opts)
      _ -> :ok
    end

    result
  end

  defp fetch_xml_live(path) do
    rate_limit_delay()
    url = @endpoint <> path

    case Req.get(url, req_options()) do
      {:ok, %Req.Response{status: 200, body: body, headers: headers}} ->
        case get_content_type(headers) do
          :xml -> {:ok, body}
          :html -> {:ok, :html, body}
          _ -> {:ok, body}
        end

      {:ok, %Req.Response{status: 307}} ->
        # Try with /made/ path for older legislation
        if not String.contains?(path, "made") do
          fetch_xml_live(String.replace(path, "data.xml", "made/data.xml"))
        else
          {:error, 307, "Temporary redirect for #{path}"}
        end

      {:ok, %Req.Response{status: 404}} ->
        # Try without /made/ if present
        if String.contains?(path, "/made/") do
          fetch_xml_live(String.replace(path, "/made", ""))
        else
          {:error, 404, "Not found: #{path}"}
        end

      {:ok, %Req.Response{status: status}} ->
        {:error, status, "Unexpected status #{status} for #{path}"}

      {:error, exception} ->
        {:error, 0, "Request failed: #{inspect(exception)}"}
    end
  end

  defp handle_redirect(headers) do
    location =
      headers
      |> Enum.find(fn {k, _v} -> String.downcase(k) == "location" end)
      |> case do
        {_, location} -> location
        nil -> nil
      end

    case location do
      nil -> {:error, 301, "Redirect without location"}
      url -> {:redirect, url}
    end
  end

  defp get_content_type(headers) do
    ct =
      headers
      |> find_header("content-type")
      |> normalize_header_value()

    cond do
      String.contains?(ct, "application/xml") -> :xml
      String.contains?(ct, "text/xml") -> :xml
      String.contains?(ct, "text/html") -> :html
      String.contains?(ct, "application/xhtml+xml") -> :xhtml
      String.contains?(ct, "application/atom+xml") -> :atom
      true -> :unknown
    end
  end

  # Find header value from Req response headers (always a map)
  defp find_header(headers, name) when is_map(headers) do
    Map.get(headers, name) || Map.get(headers, String.capitalize(name))
  end

  # Normalize header value (could be string or list)
  defp normalize_header_value(nil), do: ""
  defp normalize_header_value([value | _]) when is_binary(value), do: value
  defp normalize_header_value(value) when is_binary(value), do: value
  defp normalize_header_value(_), do: ""

  @doc """
  Fetch RDF content from legislation.gov.uk.
  Sends Accept: application/rdf+xml to ensure we get RDF, not HTML.

  ## Returns
  - `{:ok, body}` - RDF/XML content as string
  - `{:error, code, message}` - Error with HTTP status code and message
  """
  @spec fetch_rdf(String.t()) :: {:ok, String.t()} | {:error, integer(), String.t()}
  def fetch_rdf(path) do
    rate_limit_delay()
    url = @endpoint <> path

    opts = Keyword.put(req_options(), :headers, [{"accept", "application/rdf+xml"}])

    case Req.get(url, opts) do
      {:ok, %Req.Response{status: 200, body: body}} ->
        {:ok, body}

      {:ok, %Req.Response{status: 404}} ->
        {:error, 404, "Not found: #{path}"}

      {:ok, %Req.Response{status: status}} ->
        {:error, status, "Unexpected status #{status} for #{path}"}

      {:error, exception} ->
        {:error, 0, "Request failed: #{inspect(exception)}"}
    end
  end

  @doc """
  Fetch a PDF from legislation.gov.uk as raw bytes.

  Accepts a path or a full legislation.gov.uk URL (as listed in
  `ukm:Alternative/@URI`, which uses `http://`); the request always goes to
  the HTTPS endpoint.
  """
  @spec fetch_pdf(String.t()) :: {:ok, binary()} | {:error, integer(), String.t()}
  def fetch_pdf(url_or_path) do
    rate_limit_delay()
    path = URI.parse(url_or_path).path
    opts = Keyword.merge(req_options(), decode_body: false, receive_timeout: 60_000)

    case Req.get(@endpoint <> path, opts) do
      {:ok, %Req.Response{status: 200, body: body}} ->
        {:ok, body}

      {:ok, %Req.Response{status: 404}} ->
        {:error, 404, "Not found: #{path}"}

      {:ok, %Req.Response{status: status}} ->
        {:error, status, "Unexpected status #{status} for #{path}"}

      {:error, exception} ->
        {:error, 0, "Request failed: #{inspect(exception)}"}
    end
  end

  @doc """
  Get the base endpoint URL.
  """
  @spec endpoint() :: String.t()
  def endpoint, do: @endpoint

  # Get Req options, using plug adapter in test environment
  defp req_options do
    base_opts = [receive_timeout: 20_000]

    if Application.get_env(:sertantai_legal, :test_mode, false) do
      Keyword.put(base_opts, :plug, {Req.Test, __MODULE__})
    else
      base_opts
    end
  end

  # Rate limit delay to avoid being blacklisted by legislation.gov.uk
  # Disabled in test mode for fast test execution
  defp rate_limit_delay do
    unless Application.get_env(:sertantai_legal, :test_mode, false) do
      delay_ms =
        Application.get_env(:sertantai_legal, :scraper_request_delay_ms, @default_delay_ms)

      Process.sleep(delay_ms)
    end
  end
end
