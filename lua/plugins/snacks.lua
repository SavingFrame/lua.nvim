require('snacks').setup({
  indent = {
    enabled = true,
    chunk = {
      enabled = true,
    },
  },
  lazygit = {
    enabled = true,
    config = {
      os = {
        editPreset = 'nvim-remote',
        -- Use the Nushell preset's flow, but open in the current window, not a new tab.
        edit = [[if ($env.NVIM? | is-empty) { nvim -- {{filename}} } else { nvim --server $env.NVIM --remote-send "q"; nvim --server $env.NVIM --remote {{filename}} }]],
        editAtLine = [[if ($env.NVIM? | is-empty) { nvim +{{line}} -- {{filename}} } else { nvim --server $env.NVIM --remote-send "q"; nvim --server $env.NVIM --remote {{filename}}; nvim --server $env.NVIM --remote-send ":{{line}}<CR>" }]],
      },
    },
  },
  input = { enabled = true },
  picker = {
    formatters = {
      file = {
        truncate = 120,
      },
    },
    previewers = {
      git = {
        native = true,
      },
    },
  },
  notifier = {
    enabled = true,
  },
  quickfile = { enabled = true },
  scope = { enabled = true },
  statuscolumn = { enabled = false },
  words = { enabled = false },
})
