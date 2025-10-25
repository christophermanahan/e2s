-- e2s Neovim Integration Example
-- Add this to your Neovim config (e.g., ~/.config/nvim/lua/mappings.lua)

local map = vim.keymap.set

-- ALT+2: Toggle e2s (EC2 browser) with profile/region selection on first open
map({ "n", "t" }, "<A-2>", function()
  require("nvchad.term").toggle {
    pos = "float",
    id = "e2sTerm",
    float_opts = {
      row = 0.05,  -- Offset from top
      col = 0.05,  -- Offset from left
      width = 0.9, -- 90% of screen width
      height = 0.9, -- 90% of screen height
      border = "single",
      title = " 󰸏 e2s - EC2 Browser ",
      title_pos = "center",
    },
  }

  -- Auto-start e2s on first open
  if not _G.e2s_started then
    vim.defer_fn(function()
      _G.e2s_started = true
      local bufnr = vim.api.nvim_get_current_buf()
      if vim.bo[bufnr].buftype == "terminal" then
        local chan = vim.b[bufnr].terminal_job_id
        if chan then
          vim.api.nvim_chan_send(chan, "e2s\n")
        end
      end
    end, 200)
  end
end, { desc = "terminal toggle e2s EC2 browser" })

-- Optional: Add to your terminal kill mapping to reset the flag
-- Add this to your ALT+p (kill terminal) mapping:
--
-- map({ "n", "t" }, "<A-p>", function()
--   local bufnr = vim.api.nvim_get_current_buf()
--   if vim.bo[bufnr].buftype == "terminal" then
--     -- ... existing kill logic ...
--     _G.e2s_started = false  -- Reset flag
--   end
-- end, { desc = "kill any floating terminal" })
