defmodule ErlangOrchestrator.ContractsSignalTest do
  use ExUnit.Case, async: true

  alias ErlangOrchestrator.Contracts.Signal

  test "normalizes a business signal" do
    assert {:ok, signal} =
             Signal.normalize(%{
               "type" => "noc.alert.changed",
               "source" => "noc",
               "subject" => %{"case_id" => "case_1"},
               "risk_tier" => "1",
               "payload" => %{"summary" => "disk warning"}
             })

    assert signal.signal_id =~ "sig_"
    assert signal.source == "noc"
    assert signal.risk_tier == 1
    assert signal.subject["case_id"] == "case_1"
  end

  test "rejects signals without required fields" do
    assert {:error, {:missing_fields, _fields}} = Signal.normalize(%{"type" => "x"})
  end
end
