{
  config,
  pkgs,
  pkgsUnstable,
  ...
}: let
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  bunfig = {
    install.registry = "https://registry.npmmirror.com";
  };
  javaPackage = pkgs.graalvmPackages.graalvm-ce;
  llvmPackages = pkgs.rustc.passthru.llvmPackages;
  leanPackage =
    if isDarwin
    then
      pkgs.symlinkJoin {
        name = "lean4-wrapped-${pkgs.lean4.version}";
        paths = [pkgs.lean4];
        nativeBuildInputs = [pkgs.makeWrapper];
        postBuild = ''
          for bin in lean lake leanc; do
            if [ -e "$out/bin/$bin" ]; then
              wrapProgram "$out/bin/$bin" \
                --set-default LEAN_CC "${pkgs.stdenv.cc}/bin/cc"
            fi
          done
        '';
      }
    else pkgs.lean4;
in {
  home.packages = with pkgs;
    [
      editorconfig-checker
      # LLVM / C/C++
      llvmPackages.libllvm
      llvmPackages.llvm
      lit
      lld
      mold
      # Rust
      cargo
      cargo-llvm-cov
      clippy
      rustc
      rustfmt
      rust-analyzer
      # JavaScript / TypeScript
      biome
      typescript
      # Nix
      nixd
      # Scheme
      chez
      # Lean
      leanPackage
      # Lua
      stylua
      # Scala
      (scalafmt.override {
        jre = javaPackage;
      })
      (mill.override {
        jre = javaPackage;
      })
      (metals.override {
        jre = javaPackage;
      })
    ]
    ++ pkgs.lib.optionals (!isDarwin) [
      gcc
    ]
    ++ (with pkgsUnstable; [
      # C3
      c3c
      # Odin
      odin
    ]);

  programs.cargo = {
    enable = true;
    settings.source = {
      crates-io.replace-with = "ustc";
      ustc.registry = "sparse+https://mirrors.ustc.edu.cn/crates.io-index/";
    };
  };

  programs.bun = {
    enable = true;
    package = pkgs.bun;
    settings = bunfig;
  };

  programs.java = {
    enable = true;
    package = javaPackage;
  };

  home.file.".bunfig.toml".source = (pkgs.formats.toml {}).generate "bun-config" bunfig;
}
