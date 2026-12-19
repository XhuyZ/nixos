{ inputs, ... }:
{
  additions = final: _prev: import ../../pkgs { pkgs = final; };

  modifications = final: prev: {
    cloud-hypervisor = final.unstable.cloud-hypervisor;
  };

  stable-packages = final: _prev: {
    stable = import inputs.nixpkgs {
      system = final.stdenv.hostPlatform.system;
      config.allowUnfree = true;
    };
  };

  unstable-packages = final: _prev: {
    unstable = import inputs.nixpkgs-unstable {
      system = final.stdenv.hostPlatform.system;
      config.allowUnfree = true;
    };
  };
}
