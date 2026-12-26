{ pkgs-unstable, ... }:
{
  imports = [
    ./nixos/clanker-llm.nix
    ./nixos/desktop.nix
    ./nixos/tester.nix
    ./nixos/tools/docker.nix
    ./nixos/tools/stable.nix
    ((import ./nixos/tools/unstable.nix) { inherit pkgs-unstable; })
  ];
}
