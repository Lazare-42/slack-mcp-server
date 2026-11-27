{
  description = "Slack MCP server (korotovsky/slack-mcp-server) — Nix packaging";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" "x86_64-darwin" ];
      forAll = f: nixpkgs.lib.genAttrs systems (s: f nixpkgs.legacyPackages.${s});

      mkSlackMcp = pkgs: pkgs.buildGoModule {
        pname = "slack-mcp-server";
        version = "1.3.0";
        src = pkgs.lib.cleanSource ./.;
        subPackages = [ "cmd/slack-mcp-server" ];
        vendorHash = "sha256-+uQRODO9oL8mGKBmdghTxE6R9Fz+3GJFVTi17306gT8=";
        env.CGO_ENABLED = "0";
        ldflags = [ "-s" "-w" ];
        # Upstream tests hit the network / need Slack tokens.
        doCheck = false;
        meta = {
          description = "Slack MCP server (stdio / SSE / streamable HTTP)";
          license = pkgs.lib.licenses.mit;
          mainProgram = "slack-mcp-server";
        };
      };
    in {
      packages = forAll (pkgs: rec {
        slack-mcp-server = mkSlackMcp pkgs;
        default = slack-mcp-server;
      });
      overlays.default = final: prev: { slack-mcp-server = mkSlackMcp final; };
    };
}
