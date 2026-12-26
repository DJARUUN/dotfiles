return {
	"echasnovski/mini.icons",
	config = function()
		local icons = require("mini.icons")
		icons.setup({
			extension = {
				re = { glyph = "", hl = "MiniIconsOrange" },
				bliss = { glyph = "󱡓", hl = "MiniIconsYellow" },
			},
		})
		icons.mock_nvim_web_devicons()
	end,
}
