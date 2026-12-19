{ inputs, ... }:
{
  additions = final: _prev: import ../../pkgs { pkgs = final; };

  modifications = final: prev: {
    cloud-hypervisor =
      inputs.nixpkgs-unstable.legacyPackages.${prev.stdenv.hostPlatform.system}.cloud-hypervisor;
  };
  stable-packages = final: _prev: {
    stable = import inputs.nixpkgs {
      system = final.stdenv.hostPlatform.system;
      config.allowUnfree = true;
    };
  };
}
