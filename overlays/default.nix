{ inputs, ... }:
{
  additions = final: _prev: import ../../pkgs { pkgs = final; };

  modifications = final: prev: {
    unstable = import inputs.nixpkgs-unstable {
      system = prev.stdenv.hostPlatform.system;
      config.allowUnfree = true;
    };

    cloud-hypervisor = final.unstable.cloud-hypervisor;
  };

  stable-packages = final: _prev: {
    stable = import inputs.nixpkgs {
      system = final.stdenv.hostPlatform.system;
      config.allowUnfree = true;
    };
  };
}
