local hostname = vim.loop.os_gethostname() or ""
-- https://nix-community.github.io/nixd/md_nixd_2docs_2configuration.html
local flake = '(builtins.getFlake "' .. os.getenv("HOME") .. '/nix-conf")'
local options = {}

if hostname:match("nixos-.*") ~= nil then
  options = {
    nixos = { expr = flake .. ".nixosConfigurations." .. hostname .. ".options" },
    -- nixos with hm module
    home_manager = {
      expr = flake .. ".nixosConfigurations." .. hostname .. ".options.home-manager.users.type.getSubOptions []",
    },
  }
else
  -- standalone home-manager (no nixosConfiguration for this host)
  options = { home_manager = { expr = flake .. ".homeConfigurations.ubuntu-cli.options" } }
end

vim.lsp.config("nixd", {
  settings = {
    nixd = {
      nixpkgs = { expr = "import " .. flake .. ".inputs.nixpkgs { }" },
      options = options,
    },
  },
})
-- vim: sw=2 ts=2 expandtab
