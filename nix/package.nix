{
  lib,
  stdenv,
  makeWrapper,
  nodejs_24,
  python3,
  yarn-berry_4,
}:
let
  yarn-berry = yarn-berry_4.override { nodejs = nodejs_24; };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "backstage";
  version = (lib.importJSON ../package.json).version;

  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [
      ../.yarnrc.yml
      ../app-config.yaml
      ../app-config.production.yaml
      ../backstage.json
      ../package.json
      ../packages
      ../tsconfig.json
      ../yarn.lock
    ];
  };

  missingHashes = ../missing-hashes.json;
  offlineCache = yarn-berry.fetchYarnBerryDeps {
    inherit (finalAttrs) src missingHashes;
    hash = "sha256-6/dH0drk+op+3+022N6/dolWrbWwvAIskTu7/5ZMWG4=";
  };

  nativeBuildInputs = [
    makeWrapper
    nodejs_24
    python3
    yarn-berry
    yarn-berry.yarnBerryConfigHook
  ];

  buildPhase = ''
    runHook preBuild
    yarn tsc
    yarn build:backend
    yarn workspaces focus --all --production
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib/backstage
    tar -xzf packages/backend/dist/bundle.tar.gz -C $out/lib/backstage
    cp -r node_modules app-config.yaml app-config.production.yaml $out/lib/backstage
    makeWrapper ${lib.getExe nodejs_24} $out/bin/backstage \
      --chdir $out/lib/backstage \
      --set-default NODE_ENV production \
      --add-flags "packages/backend --config app-config.yaml --config app-config.production.yaml"
    runHook postInstall
  '';

  meta.mainProgram = "backstage";
})
