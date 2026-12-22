{
  inputs = {
    nixpkgs = {
      url = "github:nixos/nixpkgs/nixos-unstable";
    };
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    xwayland-satellite = {
      url = "github:olivierlemoal/xwayland-satellite";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    claude-code = {
      url = "github:sadjow/claude-code-nix";
    };
    pwndbg = {
      url = "github:pwndbg/pwndbg";
    };
    llm-agents = {
      url = "github:numtide/llm-agents.nix";
    };
    nix-pia-vpn = {
      url = "github:rcambrj/nix-pia-vpn";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nixpkgs,
    nixos-hardware,
    ...
  } @ attrs: let
    system = "x86_64-linux";
    pkgs = import nixpkgs {
      inherit system;
      config.allowUnfreePredicate = pkg: true;
    };
  in {
    nixosConfigurations.stryver = nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = attrs // {inherit pkgs system;};
      modules = [
        ./sys/common.nix
        ./sys/graphical.nix
        ./sys/stryver.nix
        nixos-hardware.nixosModules.framework-12th-gen-intel
      ];
    };
    nixosConfigurations.copperfield = nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = attrs // {inherit pkgs system;};
      modules = [
        ./sys/common.nix
        ./sys/graphical.nix
        ./sys/copperfield.nix
      ];
    };

    nixosConfigurations.estella = nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = attrs // {inherit pkgs system;};
      modules = [
        ./sys/common.nix
        ./sys/graphical.nix
        ./sys/server.nix
        ./sys/estella.nix
        ./sys/pia.nix
      ];
    };
  };
}
