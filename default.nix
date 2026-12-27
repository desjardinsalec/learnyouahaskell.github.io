# Pinned, so that everyone gets the same GHC and the same GHCi output.
# To upgrade, change the release and the GHC version, then run `make nix-check-ghci`.
{ pkgs ? import (fetchTarball "https://channels.nixos.org/nixos-26.11/nixexprs.tar.xz") {}
  # The check job turns this on. The deploy doesn't, so a test can't block it.
, runTests ? false
}:

let
  haskellPackages = pkgs.haskell.packages.ghc912;

  # Only the site generator's own files, so that editing chapters doesn't rebuild it
  src = pkgs.lib.fileset.toSource {
    root = ./.;
    fileset = pkgs.lib.fileset.unions [ ./lyah-site.cabal ./site.hs ./src ./tests ];
  };

  maybeCheck = if runTests then pkgs.lib.id else pkgs.haskell.lib.dontCheck;
in
# Nobody reads the generator's API docs, and Haddock sometimes hangs
(maybeCheck (pkgs.haskell.lib.dontHaddock (haskellPackages.callCabal2nix "lyah-site" src {}))).overrideAttrs (old: {
  passthru = (old.passthru or {}) // {
    # GHCi with the packages that the book uses
    ghci = haskellPackages.ghcWithPackages (p: [ p.random ]);
  };
})
