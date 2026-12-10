return {
  "nosduco/remote-sshfs.nvim",
  dependencies = { "nvim-telescope/telescope.nvim", "nvim-lua/plenary.nvim" },
  opts = {
    connections = {
      ssh_configs = {
        vim.fn.expand("$HOME") .. "/.ssh/config",
      },
      sshfs_args = {
        "-o reconnect",
        "-o ConnectTimeout=5",
      },
    },
    mounts = {
      base_dir = vim.fn.expand("$HOME") .. "/.sshfs/",
      unmount_on_exit = true,
    },
  },
  keys = {
    { "<leader>rc", "<cmd>RemoteSSHFSConnect<cr>", desc = "Remote SSHFS: Connect" },
    { "<leader>rd", "<cmd>RemoteSSHFSDisconnect<cr>", desc = "Remote SSHFS: Disconnect" },
    { "<leader>re", "<cmd>RemoteSSHFSEdit<cr>", desc = "Remote SSHFS: Edit SSH config" },
  },
}
