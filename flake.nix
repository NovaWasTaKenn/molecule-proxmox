{
  description = "Homelab env";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  };

  outputs = {
    self,
    nixpkgs,
  }: let
    pkgs = import nixpkgs {
      system = system;
    };
    system = "x86_64-linux";
    python = pkgs.python312;
    molecule-proxmox = python.pkgs.buildPythonPackage rec {
      pname = "molecule_proxmox";
      version = "1.1.0";
      format = "pyproject";
      propagateBuildInputs = with pkgs; [
        ansible
        python312Packages.pyflakes
        python312Packages.pylint
        python312Packages.yamllint
        python312Packages.pytest
        python312Packages.twine
      ];

      src = pkgs.fetchPypi {
        inherit pname version;
        hash = "sha256-RUm0N34+nGyQHd4Y/rzzLpJy8v77zw0UApDhgsao5Lk=";
      };

      # reverse the dependency
      pythonRemoveDeps = ["molecule"];

      dependencies = with pkgs; [
        molecule
        python312Packages.tox
        python312Packages.proxmoxer
        python312Packages.pyyaml
        python312Packages.requests
      ];

      nativeBuildInputs = [
        pkgs.python312Packages.setuptools
      ];

      pythonImportsCheck = [pname];

      # Tests require container runtimes
      doCheck = true;

      meta = {
        description = "Ansible Molecule Driver plugin to manage instances on a Proxmox VE hypervisor cluster";
      };
    };
  in {
    packages.${system}.molecule-proxmox = molecule-proxmox;
    defaultPackage.${system} = self.packages.${system}.molecule-proxmox;
  };
}
