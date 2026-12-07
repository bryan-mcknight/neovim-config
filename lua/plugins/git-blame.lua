return {
	"f-person/git-blame.nvim",
	event = "VeryLazy",
	opts = {
		enabled = true,
		display_virtual_text = false,
		date_format = "%r",
		message_template = " <author> • <date> • <summary>",
		max_commit_summary_length = 30,
	},
}
