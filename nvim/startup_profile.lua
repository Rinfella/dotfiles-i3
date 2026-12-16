local profile = require("profile")
local results = profile.start()
vim.cmd("autocmd VimEnter * lua print(profile.stop())")
return results
