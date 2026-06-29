defmodule ErlangOrchestrator.Ports.NOCClient do
  @moduledoc "Compatibility client for current NOC `/loop-console/v1/*` APIs."

  alias ErlangOrchestrator.Ports.NOCSignature

  def get(path) do
    request(:get, path, %{})
  end

  def post(path, body) do
    request(:post, path, body)
  end

  defp request(method, path, body) do
    config = Application.get_env(:erlang_orchestrator, :ports, [])
    base_url = Keyword.get(config, :noc_base_url, "")
    secret = Keyword.get(config, :noc_loop_console_secret, "")

    if base_url == "" or secret == "" do
      {:error, :noc_client_not_configured}
    else
      timestamp = DateTime.utc_now() |> DateTime.to_iso8601()
      encoded = Jason.encode!(body)

      headers = [
        {"content-type", "application/json"},
        {"x-noc-loop-identity", "observatory"},
        {"x-noc-loop-timestamp", timestamp},
        {"x-noc-loop-signature",
         NOCSignature.sign(secret, Atom.to_string(method), path, timestamp, body)}
      ]

      Finch.build(method, base_url <> path, headers, encoded)
      |> Finch.request(ErlangOrchestrator.Finch)
    end
  end
end
