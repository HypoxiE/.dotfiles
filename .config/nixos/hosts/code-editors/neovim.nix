{...}: {
  programs.nixvim = {
    enable = true;
    plugins.web-devicons.enable = true;

    plugins = {
      nvim-tree.enable = true;
      telescope.enable = true;

      overseer = {
        enable = true;
      };
      treesitter = {
        enable = true;
        settings = {
          ensure_installed = ["python" "LaTeX"];
        };
      };
      lsp.enable = true;
      toggleterm.enable = true;
    };

    keymaps = [
      {
        mode = "t";
        key = "<C-t>";
        action = "<C-\\><C-n>:ToggleTerm<CR>";
      }
      {
        mode = "n";
        key = "<C-t>";
        action = ":ToggleTerm<CR>";
      }
      {
        mode = "n";
        key = "<C-n>";
        action = ":NvimTreeToggle<CR>";
      }
      {
        mode = "n";
        key = "<C-l>";
        action = ":nohlsearch<CR>";
      }
      {
        mode = "n";
        key = "<F5>";
        action = ":w | silent !xelatex %:p<CR>";
      }
      {
        mode = "n";
        key = "<leader>c";
        action = "<cmd>lua if vim.o.clipboard == 'unnamedplus' then vim.o.clipboard = '' else vim.o.clipboard = 'unnamedplus' end<CR>";
      }
    ];

    opts = {
      number = true;
      relativenumber = true;

      expandtab = false;
      tabstop = 4;
      shiftwidth = 4;
      softtabstop = 4;

      cursorline = true;
      signcolumn = "yes";
      clipboard = "unnamedplus";
    };
  };
  programs.neovim.defaultEditor = true;
}
