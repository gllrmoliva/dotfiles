local state_home = vim.env.XDG_STATE_HOME
if not state_home or state_home == "" then
	state_home = vim.fn.expand("~/.local/state")
end

local ok, spec = pcall(dofile, state_home .. "/omarchy/current/theme/neovim.lua")
if ok and type(spec) == "table" then
	return spec
end

return { { "LazyVim/LazyVim", opts = { colorscheme = "habamax" } } }
