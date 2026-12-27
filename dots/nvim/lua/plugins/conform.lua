return {
	"stevearc/conform.nvim",
	opts = {
		format_on_save = {
			lsp_format = "fallback", -- use the LSP if no formatter is available
			async = false,
			timeout_ms = 2000, -- give slower formatters time to finish
		},
		formatters_by_ft = {
			python = { "ruff_format" },
			nix = { "alejandra" },
			rust = { "rustfmt" },
			tex = { "latexindent" },
		},
		formatters = {
			-- without this, latexindent leaves an indent.log in the working directory
			latexindent = { prepend_args = { "-g", "/dev/null" } },
		},
	},
}
