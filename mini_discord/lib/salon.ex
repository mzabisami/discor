defmodule MiniDiscord.Salon do
  use GenServer

  def start_link(name) do
    GenServer.start_link(
      __MODULE__,
      %{name: name, clients: [], monitors: %{}, historique: []},
      name: via(name)
    )
  end

  def rejoindre(salon, pid), do: GenServer.call(via(salon), {:rejoindre, pid})
  def quitter(salon, pid),   do: GenServer.call(via(salon), {:quitter, pid})
  def broadcast(salon, msg), do: GenServer.cast(via(salon), {:broadcast, msg})
  def lister do
    Registry.select(MiniDiscord.Registry, [{{:"$1", :_, :_}, [], [:"$1"]}])
  end

  def init(state), do: {:ok, state}

  def handle_call({:rejoindre, pid}, _from, state) do
    if pid in state.clients do
      {:reply, :ok, state}
    else
      ref = Process.monitor(pid)

      Enum.reverse(state.historique)
      |> Enum.each(fn msg -> send(pid, {:message, msg}) end)

      new_state = %{
        state
        | clients: [pid | state.clients],
          monitors: Map.put(state.monitors, pid, ref)
      }

      {:reply, :ok, new_state}
    end
  end

  def handle_call({:quitter, pid}, _from, state) do
    if ref = Map.get(state.monitors, pid) do
      Process.demonitor(ref, [:flush])
    end

    new_state = %{
      state
      | clients: List.delete(state.clients, pid),
        monitors: Map.delete(state.monitors, pid)
    }

    {:reply, :ok, new_state}
  end

  def handle_cast({:broadcast, msg}, state) do
    for pid <- state.clients do
      send(pid, {:message, msg})
    end

    new_historique = [msg | state.historique] |> Enum.take(10)

    {:noreply, %{state | historique: new_historique}}
  end

  def handle_info({:DOWN, _ref, :process, pid, _reason}, state) do
    new_state = %{
      state
      | clients: List.delete(state.clients, pid),
        monitors: Map.delete(state.monitors, pid)
    }

    {:noreply, new_state}
  end

  defp via(name), do: {:via, Registry, {MiniDiscord.Registry, name}}
end
