{
  description = "Emaxy a Vanilla Emacs Config For Irix";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs, ... }: {
    homeManagerModules.default =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      {
        programs.emacs = {
          enable = true;
          package = if pkgs.stdenv.hostPlatform.isDarwin then pkgs.emacs else pkgs.emacs-pgtk;
          extraPackages = epkgs: [
            epkgs.vterm
            epkgs.meow
            epkgs.pdf-tools
            epkgs.treesit-grammars.with-all-grammars
          ];
        };

        services.emacs = {
          enable = true;
          client.enable = true;
        };

        home.packages = with pkgs; [
          # Core tools
          git
          ripgrep
          fd
          findutils
          gnumake
          libvterm
          sqlite
          direnv
          nodejs # Requis par copilot.el

          # Academic & Writing (Typst, LaTeX, UML, Spellcheck)
          typst
          tinymist # LSP pour Typst
          texlab # LSP pour LaTeX
          plantuml
          (hunspell.withDicts (
            dicts: with dicts; [
              fr-any
              en_US
            ]
          ))

          # LSP Servers & Formatters (SMI / IIA)
          nil # Nix LSP
          nixfmt # Nix formatter (utilisé par Apheleia; nixfmt-rfc-style was merged into nixfmt)
          clang-tools # C / C++ LSP (clangd)
          rust-analyzer # Rust LSP
          pyright # Python LSP
          ruff # Python linter/formatter
          typescript-language-server # TS/JS LSP for Emacs (was: nodePackages.typescript-language-server)
          vscode-langservers-extracted # HTML / CSS / JSON LSP
        ];

        xdg.configFile."emacs".source =
          config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dev/emaxy/dots";
      };
  };
}
