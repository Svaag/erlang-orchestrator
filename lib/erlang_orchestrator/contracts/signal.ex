defmodule ErlangOrchestrator.Contracts.Signal do
  @moduledoc """
  Transport-neutral event accepted by the orchestration control plane.

  This is the BEAM-native equivalent of the current cross-loop wake events:
  Alertmanager/Icinga alerts, GitHub issue changes, NOC LHP updates, Knowledge
  context changes, and scheduled reconciles all normalize into this shape.
  """

  @type t :: %__MODULE__{
          signal_id: String.t(),
          type: String.t(),
          source: String.t(),
          subject: map(),
          correlation_id: String.t() | nil,
          risk_tier: non_neg_integer(),
          authority_refs: list(map()),
          payload: map(),
          occurred_at: DateTime.t()
        }

  @derive Jason.Encoder
  defstruct [
    :signal_id,
    :type,
    :source,
    :subject,
    :correlation_id,
    :occurred_at,
    risk_tier: 0,
    authority_refs: [],
    payload: %{}
  ]

  @required ~w(type source subject)a

  def normalize(attrs) when is_map(attrs) do
    with :ok <- require_fields(attrs),
         {:ok, occurred_at} <-
           parse_time(Map.get(attrs, "occurred_at") || Map.get(attrs, :occurred_at)) do
      {:ok,
       %__MODULE__{
         signal_id:
           text(Map.get(attrs, "signal_id") || Map.get(attrs, :signal_id) || new_id("sig")),
         type: text(Map.get(attrs, "type") || Map.get(attrs, :type)),
         source: text(Map.get(attrs, "source") || Map.get(attrs, :source)),
         subject: map_value(Map.get(attrs, "subject") || Map.get(attrs, :subject)),
         correlation_id:
           optional_text(Map.get(attrs, "correlation_id") || Map.get(attrs, :correlation_id)),
         risk_tier: integer(Map.get(attrs, "risk_tier") || Map.get(attrs, :risk_tier) || 0),
         authority_refs:
           list_value(Map.get(attrs, "authority_refs") || Map.get(attrs, :authority_refs)),
         payload: map_value(Map.get(attrs, "payload") || Map.get(attrs, :payload)),
         occurred_at: occurred_at
       }}
    end
  end

  def normalize(_attrs), do: {:error, :invalid_signal}

  defp require_fields(attrs) do
    missing =
      Enum.filter(@required, fn field ->
        is_nil(Map.get(attrs, field)) and is_nil(Map.get(attrs, Atom.to_string(field)))
      end)

    if missing == [], do: :ok, else: {:error, {:missing_fields, missing}}
  end

  defp parse_time(nil), do: {:ok, DateTime.utc_now()}
  defp parse_time(%DateTime{} = value), do: {:ok, value}

  defp parse_time(value) when is_binary(value) do
    case DateTime.from_iso8601(value) do
      {:ok, parsed, _offset} -> {:ok, parsed}
      _ -> {:error, :invalid_occurred_at}
    end
  end

  defp parse_time(_value), do: {:error, :invalid_occurred_at}

  defp text(value), do: value |> to_string() |> String.trim()

  defp optional_text(nil), do: nil
  defp optional_text(value), do: text(value)

  defp integer(value) when is_integer(value), do: max(value, 0)

  defp integer(value) when is_binary(value) do
    case Integer.parse(value) do
      {parsed, _rest} -> max(parsed, 0)
      :error -> 0
    end
  end

  defp integer(_value), do: 0

  defp map_value(value) when is_map(value), do: value
  defp map_value(_value), do: %{}

  defp list_value(value) when is_list(value), do: value
  defp list_value(_value), do: []

  defp new_id(prefix), do: "#{prefix}_#{System.unique_integer([:positive, :monotonic])}"
end
