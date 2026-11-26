local BookRPC = require("core_stella/book_rpc")
AddModRPCHandler("stella_book", "request", BookRPC.HandleRequest)
AddClientModRPCHandler("stella_book", "ack", BookRPC.Acknowledge)
