defmodule CreditCardLedgerHTTP.Handler do
  @moduledoc false
  import Plug.Conn

  def index(conn) do
    conn
    |> put_resp_content_type("text/plain")
    |> send_resp(:ok, "ola")
  end
end
