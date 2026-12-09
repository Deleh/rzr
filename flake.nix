{
  description = "A simple command line frontend for OpenRazer";
  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  outputs = { self, nixpkgs }@inputs:
    let
      forAllSystems = nixpkgs.lib.genAttrs nixpkgs.lib.platforms.unix;

      nixpkgsFor = forAllSystems (system: import nixpkgs {
        inherit system;
      });
    in
    {
      packages = forAllSystems (system:
        let
          pkgs = nixpkgsFor.${system};
        in
        {
          rzr =
            pkgs.python3Packages.buildPythonPackage {
              pname = "rzr";
              version = "0.0.0";
              src = self;
              pyproject = true;
              build-system = with pkgs; [
                python3Packages.setuptools
              ];
              propagatedBuildInputs = with pkgs; [
                python3Packages.colour
                python3Packages.openrazer
                python3Packages.toml
              ];
            };
          default = self.packages.${system}.rzr;
        }
      );

      devShells = forAllSystems (system:
        let
          pkgs = nixpkgsFor.${system};
        in
        {
          rzr = pkgs.mkShell {
            buildInputs = with pkgs; [
              python3
              python3Packages.colour
              python3Packages.openrazer
              python3Packages.toml

            ];
          };
          default = self.devShells.${system}.rzr;
        }
      );
    };
}
