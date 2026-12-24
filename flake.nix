{
  description = "Quantile organization profile";

  inputs = {
    factory.url = "github:quantile-co/factory/acea4180084202956b44ab0f4c2cfcb6fd3f5682";
    nixpkgs.follows = "factory/nixpkgs";
  };

  outputs =
    inputs:
    let
      lib = inputs.nixpkgs.lib;
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      project =
        { config, pkgs, ... }:
        let
          factory = config.quantile-co.factory;
          agents = inputs.factory.inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
          copy = source: {
            inherit source;
            mode = "copy";
          };
        in
        {
          quantile-co.factory = {
            # Workflow steps run Factory's Worker from this pinned revision.
            github.workflows.source = inputs.factory;
            nixcache = {
              publicKey = "quantile-co-cache-1:BTf3y3kWIqF9UNZxQa4DeLAnYLHqnHDKhTPPeKbo8bg=";
              signingSecret = "sec_nbsm8f42nk";
            };
            flake.packages = {
              direnv = pkgs.direnv;
              renovate = factory.renovate.package;
            };
            flake.devShell = {
              inherit (factory.files) shellHook;
              packages = [
                pkgs.bash
                pkgs.coreutils
                pkgs.diffutils
                pkgs.direnv
                pkgs.git
                pkgs.git-lfs
                pkgs.jq
                pkgs.nix
                pkgs.nodejs_26
                pkgs.pnpm
                pkgs.gh
                pkgs.namespace-cli
                pkgs.actionlint
                pkgs.gitleaks
                pkgs.semgrep
                pkgs.shellcheck
                pkgs.shfmt
                pkgs.taplo
                pkgs.trivy
                pkgs.typos
                pkgs.vale
                pkgs.yamllint
                agents.amp
                factory.amp.nixcache.package
                agents.hunk
                pkgs.clickhouse
                factory.clickhousectl.package
                factory.langfuse.package
                factory.prek.package
                factory.prek.tools.package
                factory.nixfmt.package
                factory.deadnix.package
                factory.statix.package
                factory.editorconfig.checker.package
                factory.markdownlint-cli2.package
              ];
            };
            files.entries = {
              ".semgrep/typescript" = copy (factory.semgrep.rulesDir + "/typescript");
              ".semgrep/tests/typescript" = copy (factory.semgrep.test.fixturesDir + "/typescript");
              "README.md" = {
                source = factory.readme.withProject {
                  name = "Quantile organization profile";
                  description = "Quantile organization profile";
                };
                mode = "seed";
              };
              "package.json" = {
                source = factory.pnpm.packageJsonFile;
                mode = "seed";
              };
              "pnpm-workspace.yaml" = {
                source = factory.pnpm.workspaceFile;
                mode = "seed";
              };
              "turbo.json" = {
                source = factory.turbo.configFile;
                mode = "seed";
              };
              ".gitignore" = copy factory.git.ignoreFile;
              ".envrc" = copy factory.direnv.configFile;
              ".agents/setup" = copy factory.amp.setupFile;
              ".agents/resume" = copy factory.amp.resumeFile;
              ".amp/plugins/factory.ts" = copy factory.amp.pluginFile;
              ".husky/pre-push" = copy factory.husky.prePushFile;
              ".editorconfig" = copy factory.editorconfig.configFile;
              ".editorconfig-checker.json" = copy factory.editorconfig.checker.configFile;
              ".markdownlint-cli2.jsonc" = copy factory.markdownlint-cli2.configFile;
              ".pre-commit-config.yaml" = copy factory.prek.configFile;
              ".gitleaks.toml" = copy factory.gitleaks.configFile;
              ".cz.toml" = copy factory.commitizen.configFile;
              ".shellcheckrc" = copy factory.shellcheck.configFile;
              "statix.toml" = copy (
                pkgs.writeText "statix.toml" ''
                  disabled = ["manual_inherit_from"]
                ''
              );
              "taplo.toml" = copy factory.taplo.configFile;
              "trivy.yaml" = copy factory.trivy.configFile;
              "typos.toml" = copy factory.typos.configFile;
              ".vale.ini" = copy factory.vale.configFile;
              ".vale" = copy factory.vale.stylesDirectory;
              ".yamllint.yaml" = copy factory.yamllint.configFile;
              ".oxlintrc.json" = copy factory.oxlint.configFile;
              ".oxlint/plugin.ts" = copy factory.oxlint.pluginFile;
              ".oxfmtrc.json" = copy factory.oxfmt.configFile;
              "tsconfig.json" = copy (
                factory.typescript.withOverrides {
                  compilerOptions = {
                    module = "ESNext";
                    moduleResolution = "Bundler";
                    allowImportingTsExtensions = true;
                    types = [ "node" ];
                  };
                  include = [ ".amp/plugins/*.ts" ];
                  exclude = [
                    "**/dist/**"
                    "**/node_modules/**"
                  ];
                }
              );
              ".github/actionlint.yaml" = copy factory.actionlint.configFile;
              ".github/check.json" = copy factory.check.configFile;
              ".github/check-squared.json" = copy factory.check.configFile;
              ".github/workflows/check.yaml" = copy factory.github.workflows.check.configFile;
              ".github/workflows/audit.yaml" = copy factory.github.workflows.audit.configFile;
              ".github/workflows/test.yaml" = copy factory.github.workflows.test.configFile;
              ".github/renovate.json" = copy factory.renovate.configFile;
              ".github/workflows/renovate.yaml" = copy factory.github.workflows.renovate.configFile;
              ".semgrep/packs/typescript.yaml" = copy factory.semgrep.packs.typescript;
              ".semgrep/packs/github-actions.yaml" = copy factory.semgrep.packs.github-actions;
              ".semgrepignore" = copy factory.semgrep.ignoreFile;
            };
          };
        };
      configurations = lib.genAttrs systems (
        system:
        (lib.evalModules {
          specialArgs = {
            pkgs = import inputs.nixpkgs {
              inherit system;
              config.allowUnfree = true;
            };
            factoryInputs = inputs.factory.inputs;
          };
          modules = [
            inputs.factory.nixModules.default
            project
          ];
        }).config.quantile-co.factory.flake.outputs
      );
    in
    {
      packages = builtins.mapAttrs (_: configuration: configuration.packages) configurations;
      devShells = builtins.mapAttrs (_: configuration: configuration.devShells) configurations;
    };
}
