defmodule ErlangOrchestrator.PortsNOCSignatureTest do
  use ExUnit.Case, async: true

  alias ErlangOrchestrator.Ports.NOCSignature

  test "canonical JSON sorts object keys recursively" do
    assert NOCSignature.canonical_json(%{"b" => 2, "a" => %{"d" => 4, "c" => 3}}) ==
             ~s({"a":{"c":3,"d":4},"b":2})
  end

  test "signatures are stable regardless of map insertion order" do
    first =
      NOCSignature.sign("secret", "POST", "/x", "2026-06-30T00:00:00Z", %{"b" => 2, "a" => 1})

    second =
      NOCSignature.sign("secret", "POST", "/x", "2026-06-30T00:00:00Z", %{"a" => 1, "b" => 2})

    assert first == second
  end
end
