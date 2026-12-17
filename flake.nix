{
  description = "Yeah Mobile: Android toolchain for building the Emacs APK";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }: let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
    android = pkgs.androidenv.composeAndroidPackages {
      cmdLineToolsVersion = "11";
      platformVersions = [ "34" ];
      buildToolsVersions = [ "34.0.0" ];
      includeNDK = true;
      ndkVersion = "27.2.12479018";
      includeEmulator = false;
      includeSources = false;
      includeSystemImages = false;
      licenseAccepted = true;
    };
  in {
    packages.${system} = {
      sdk = android.platform-tools;
      ndk = android.ndk-bin;
    };
    devShells.${system}.default = pkgs.mkShellNoCC {
      buildInputs = [
        android.platform-tools
        android.ndk-bin
        pkgs.jdk17
      ];
    };
  };
}
