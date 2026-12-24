defmodule CreditCardLedgerHTTP.Router do
  use Plug.Router
  # mix run --no-halt mantem a execucao
  import Plug.Conn

  plug(:fetch_query_params)
  plug(:match)
  plug(:dispatch)

  get("/", do: CreditCardLedgerHTTP.Handler.index(conn))

  match _ do
    send_resp(conn, :not_found, "Rota não encontrada")
  end
end
