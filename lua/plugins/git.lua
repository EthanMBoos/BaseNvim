-- In-buffer Git actions and full diff review.

-- The whole Git surface is five <leader>g keys plus three hunk actions:
--   gd  diff: uncommitted changes        gm  diff: this branch vs main/master
--   gh  history: file (visual: lines)    gH  history: whole repo
--   gb  blame                            gp/gs/gr  preview/stage/reset hunk
-- Inside any Diffview: <Tab>/<S-Tab> step through files or commits, ]c/[c
-- step through hunks, q closes, g? lists everything else.
local close_diffview = { 'n', 'q', '<cmd>DiffviewClose<CR>', { desc = 'Close Diffview' } }
require('diffview').setup {
  -- Paint the old side red and the new side green, and dim filler lines.
  enhanced_diff_hl = true,
  file_panel = { win_config = { width = 40 } },
  keymaps = {
    view = { close_diffview },
    file_panel = { close_diffview },
    file_history_panel = { close_diffview },
  },
}

local function git(...)
  local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(0))
  if not vim.uv.fs_stat(dir) then dir = vim.fn.getcwd() end
  local result = vim.system({ 'git', '-C', dir, ... }, { text = true }):wait()
  return result.code == 0 and vim.trim(result.stdout) or nil
end

-- The branch this one will merge into: the remote's default branch when it is
-- known, otherwise the first conventional name that exists.
local function main_branch()
  local head = git('rev-parse', '--abbrev-ref', 'origin/HEAD')
  if head and head ~= 'origin/HEAD' then return head end
  for _, name in ipairs { 'origin/main', 'origin/master', 'main', 'master' } do
    if git('rev-parse', '--verify', '--quiet', name) then return name end
  end
end

-- The diff keys toggle: pressed inside a Diffview they close it.
local function toggle_diff(args)
  if require('diffview.lib').get_current_view() then
    vim.cmd.DiffviewClose()
  else
    vim.cmd.DiffviewOpen { args = args and args() or {} }
  end
end

vim.keymap.set('n', '<leader>gd', function() toggle_diff() end, { desc = '[G]it [D]iff: uncommitted changes' })
vim.keymap.set('n', '<leader>gm', function()
  toggle_diff(function()
    local main = main_branch()
    if not main then
      vim.notify('No main or master branch found', vim.log.levels.WARN)
      return {}
    end
    -- Everything since this branch forked, like a merge request would show
    -- it, with the working files (uncommitted edits included) on the right.
    return { main .. '...HEAD', '--imply-local' }
  end)
end, { desc = '[G]it diff: branch vs [M]ain' })
vim.keymap.set('n', '<leader>gh', '<cmd>DiffviewFileHistory %<CR>', { desc = '[G]it [H]istory: this file' })
-- Typing : in visual mode supplies the '<,'> range, which Diffview traces
-- through history like `git log -L`.
vim.keymap.set('x', '<leader>gh', ':DiffviewFileHistory<CR>', { desc = '[G]it [H]istory: selected lines' })
vim.keymap.set('n', '<leader>gH', '<cmd>DiffviewFileHistory<CR>', { desc = '[G]it [H]istory: whole repo' })

require('gitsigns').setup {
  signs = {
    add = { text = '▎' },
    change = { text = '▎' },
    delete = { text = '' },
    topdelete = { text = '' },
    changedelete = { text = '▎' },
  },
  on_attach = function(bufnr)
    local gs = require 'gitsigns'
    local function map(mode, keys, func, desc)
      vim.keymap.set(mode, keys, func, { buffer = bufnr, desc = desc })
    end

    map('n', ']c', function()
      if vim.wo.diff then
        vim.cmd.normal { ']c', bang = true }
      else
        gs.nav_hunk('next')
      end
    end, 'Next git hunk')
    map('n', '[c', function()
      if vim.wo.diff then
        vim.cmd.normal { '[c', bang = true }
      else
        gs.nav_hunk('prev')
      end
    end, 'Previous git hunk')
    map('n', '<leader>gp', gs.preview_hunk, '[G]it [P]review hunk')
    map('n', '<leader>gs', gs.stage_hunk, '[G]it [S]tage hunk (again to unstage)')
    map('n', '<leader>gr', gs.reset_hunk, '[G]it [R]eset hunk')
    -- Who last touched each line; in the blame window s shows that commit
    -- and r re-blames from before it.
    map('n', '<leader>gb', gs.blame, '[G]it [B]lame file')
    map({ 'o', 'x' }, 'ih', gs.select_hunk, 'Select git hunk')
  end,
}
