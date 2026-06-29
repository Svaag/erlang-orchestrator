defmodule ErlangOrchestrator.Ports.NOCSignature do
  @moduledoc "HMAC validation compatible with current NOC loop-console requests."

  def verify_if_configured(conn, body) do
    secret = Application.get_env(:erlang_orchestrator, :ports, [])[:noc_loop_console_secret] || ""

    if secret == "" do
      :ok
    else
      verify(conn, body, secret)
    end
  end

  def verify(conn, body, secret) do
    identity = header(conn, "x-noc-loop-identity")
    timestamp = header(conn, "x-noc-loop-timestamp")
    signature = header(conn, "x-noc-loop-signature")

    cond do
      identity not in ["observatory", "engineering", "noc"] ->
        {:error, :invalid_identity}

      not fresh?(timestamp) ->
        {:error, :stale_timestamp}

      signature == sign(secret, conn.method, conn.request_path, timestamp, body) ->
        :ok

      true ->
        {:error, :invalid_signature}
    end
  end

  def sign(secret, method, path, timestamp, body) do
    payload = canonical_json(body || %{})
    message = Enum.join([String.upcase(method), path, timestamp, payload], "\n")

    :crypto.mac(:hmac, :sha256, secret, message)
    |> Base.encode16(case: :lower)
  end

  def canonical_json(value) when is_map(value) do
    entries =
      value
      |> Enum.sort_by(fn {key, _value} -> to_string(key) end)
      |> Enum.map(fn {key, child} ->
        Jason.encode!(to_string(key)) <> ":" <> canonical_json(child)
      end)

    "{" <> Enum.join(entries, ",") <> "}"
  end

  def canonical_json(value) when is_list(value) do
    "[" <> Enum.map_join(value, ",", &canonical_json/1) <> "]"
  end

  def canonical_json(value), do: Jason.encode!(value)

  defp fresh?(value) do
    with {:ok, parsed, _offset} <- DateTime.from_iso8601(value || "") do
      abs(DateTime.diff(DateTime.utc_now(), parsed, :second)) <= 300
    else
      _ -> false
    end
  end

  defp header(conn, name), do: conn |> Plug.Conn.get_req_header(name) |> List.first()
end
