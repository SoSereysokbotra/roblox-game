--!nonstrict
-- Server entry point. One Script wires the services; all behavior lives in
-- modules under ServerScriptService.Server, which Rojo creates from src/server.

local ThrowService = require(script.Parent.ThrowService)

ThrowService.start()
