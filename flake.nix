{
  description = "An MCP server for the Rocq proof assistant";

  # Needs memprof-limits 0.3.0 for OCaml 5.
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/15aabc6e8d56a08f7d2f8dcc94c9b0a251aa1e45";

  outputs =
    { self, nixpkgs }:
    let
      # Nixpkgs 26.11 dropped x86_64-darwin.
      forAllSystems =
        function:
        nixpkgs.lib.genAttrs [
          "x86_64-linux"
          "aarch64-linux"
          "aarch64-darwin"
        ] (system: function nixpkgs.legacyPackages.${system});

      # Rocq fixes the OCaml toolchain.
      package =
        {
          lib,
          rocq-core,
        }:
        rocq-core.ocamlPackages.buildDunePackage {
          pname = "rocq-mcp-evolve";
          version = "0-unstable";
          src = self;

          buildInputs = [
            rocq-core
            # rocq-runtime links the findlib library.
            rocq-core.ocamlPackages.findlib
            rocq-core.ocamlPackages.yojson
            rocq-core.ocamlPackages.memprof-limits
          ];

          meta = {
            description = "An MCP server for the Rocq proof assistant";
            homepage = "https://github.com/LLM4Rocq/rocq-mcp-evolve";
            license = lib.licenses.asl20;
            mainProgram = "rocq-mcp-evolve";
          };
        };
    in
    {
      packages = forAllSystems (pkgs: {
        default = pkgs.rocqPackages_9_2.callPackage package { };
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          inputsFrom = [ (pkgs.rocqPackages_9_2.callPackage package { }) ];
          # Stdlib for the tests.
          packages = [ pkgs.rocqPackages_9_2.stdlib ];
        };
      });
    };
}
