-- in lua/plugins/cmp.lua
return {
	{
		"hrsh7th/nvim-cmp",
		event = "InsertEnter",
		dependencies = {
			"hrsh7th/cmp-nvim-lsp",
			-- add other cmp sources or snippet engines here
		},
		config = function()
			local cmp = require("cmp")
			cmp.setup({
				-- nvim-cmp binds no keys by default
				mapping = cmp.mapping.preset.insert({
					["<C-y>"] = cmp.mapping.confirm({ select = true }),
				}),
				sources = {
					{ name = "nvim_lsp" },
				},
			})
		end,
	},
}
