local Signal = {}
Signal.__index = Signal

function Signal.new()
    return setmetatable({ _handlers = {} }, Signal)
end

function Signal:Connect(handler)
    local connection = { Connected = true }
    table.insert(self._handlers, handler)

    function connection:Disconnect()
        if not connection.Connected then
            return
        end

        connection.Connected = false
        for index, current in ipairs(self._handlers) do
            if current == handler then
                table.remove(self._handlers, index)
                break
            end
        end
    end

    return connection
end

function Signal:Fire(...)
    local handlers = table.clone(self._handlers)
    for _, handler in ipairs(handlers) do
        handler(...)
    end
end

return Signal
