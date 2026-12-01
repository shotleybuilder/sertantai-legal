defmodule SertantaiLegalWeb.ErrorReportingTest do
  @moduledoc """
  Error reports from requests (#211; the hub's error_reporting_test, ported):
  they carry the user and org IDs only, the configured before_send redacts
  email and JWT text, and each request starts with a clean context. The
  scrubbers themselves are tested in test/sertantai/error_tracking_test.exs
  (the fleet copy).
  """
  # Sets the global JWKS test key, so not async.
  use SertantaiLegalWeb.ConnCase, async: false

  setup :setup_auth

  setup do
    Sentry.Test.setup_sentry()
    :ok
  end

  # A JWT route (uk-lrt writes); a 400/404/422 means auth passed.
  defp authed_patch(conn, token, params) do
    conn
    |> put_req_header("authorization", "Bearer " <> token)
    |> put_req_header("content-type", "application/json")
    |> patch("/api/laws/#{Ecto.UUID.generate()}", Jason.encode!(params))
  end

  test "a report from an authenticated request carries the user and org IDs, no token, email or IP",
       %{conn: conn} do
    token = build_token(%{"email" => "someone@example.com"})

    conn = put_req_header(conn, "x-forwarded-for", "203.0.113.7")
    assert authed_patch(conn, token, %{"token" => token}).status in [400, 404, 422]

    # The endpoint ran in this process, so its context applies to the next report.
    Sentry.capture_message("probe")

    assert [event] = Sentry.Test.pop_sentry_reports()
    assert event.user[:id] == default_user_id()
    assert event.tags[:organization_id] == default_org_id()
    assert event.release == Mix.Project.config()[:version]

    report = inspect(Sentry.Event.remove_non_payload_keys(event), limit: :infinity)
    refute report =~ token
    refute report =~ "someone@example.com"
    refute report =~ "203.0.113.7"
  end

  test "the configured before_send redacts emails and JWTs in the message and exception text" do
    token = build_token(%{"email" => "someone@example.com"})

    Sentry.capture_message("sign-in failed for someone@example.com with #{token}")

    Sentry.capture_exception(%RuntimeError{message: "invalid user someone@example.com"},
      extra: %{"reason" => "token " <> token}
    )

    assert [message_event, exception_event] = Sentry.Test.pop_sentry_reports()
    assert message_event.message.formatted =~ "sign-in failed for [email] with [jwt]"
    assert hd(exception_event.exception).value == "invalid user [email]"

    report =
      inspect(Enum.map([message_event, exception_event], &Sentry.Event.remove_non_payload_keys/1),
        limit: :infinity
      )

    refute report =~ token
    refute report =~ "someone@example.com"
  end

  test "the context is cleared per request, so a later request carries no earlier user",
       %{conn: conn} do
    authed_patch(conn, build_token(), %{})
    build_conn() |> get("/health")

    Sentry.capture_message("probe")

    assert [event] = Sentry.Test.pop_sentry_reports()
    refute event.user[:id]
    refute event.tags[:organization_id]
  end
end
