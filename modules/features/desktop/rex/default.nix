{
  flake.darwinModules.rex =
    { pkgs, ... }:
    {
      hjem.users.abhi.xdg.config.files."rex/init.lua".source = ./init.lua;
    };
}
