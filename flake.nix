{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";

    wrapper-modules.url = "github:BirdeeHub/nix-wrapper-modules";

    neovim-nightly-overlay.url = "github:nix-community/neovim-nightly-overlay";
    blink-cmp.url = "github:saghen/blink.cmp";

    nixos-wsl.url = "github:nix-community/NixOS-WSL/main";
    sops-nix.url = "github:Mic92/sops-nix";

    hjem = {
      url = "github:feel-co/hjem";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    helium = {
      url = "github:schembriaiden/helium-browser-nix-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    spicetify-nix.url = "github:Gerg-L/spicetify-nix";

    pi.url = "github:lukasl-dev/pi.nix";
    jail-nix.url = "sourcehut:~alexdavid/jail.nix";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    keyframe.url = "github:abhirath-a/keyframe";

    neru.url = "github:y3owk1n/neru";

    impeccable = {
      url = "github:pbakaus/impeccable";
      flake = false;
    };

    tstack = {
      url = "github:t3dotgg/tstack";
      flake = false;
    };

    matt-skills = {
      url = "github:mattpocock/skills";
      flake = false;
    };
  };

  outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);
}
