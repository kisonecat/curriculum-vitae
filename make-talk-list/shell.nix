# shell.nix
{ pkgs ? import <nixpkgs> {} }:
let
  my-python-packages = p: with p; [
    beautifulsoup4
    python-docx
  ];
  my-python = pkgs.python3.withPackages my-python-packages;
in my-python.env

# HSA_OVERRIDE_GFX_VERSION=9.0.0 
