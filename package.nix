{
  lib,
  stdenvNoCC,
  bashNonInteractive,
  coreutils,
  curl,
  gawk,
  jq,
  makeWrapper,
  openssl,
  pass,
  scdoc,
  withPass ? true,
}:

let
  runtimeInputs = [
    coreutils
    curl
    gawk
    jq
    openssl
  ]
  ++ lib.optional withPass pass;
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "tunet-bash";
  version = "1.4.4";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [
      ./LICENSE
      ./Makefile
      ./tunet-bash.sh
      ./completions/tunet-bash.fish
      ./man/tunet-bash.1.scd
      ./systemd/tunet-bash.service
      ./systemd/tunet-bash.timer
    ];
  };

  strictDeps = true;

  nativeBuildInputs = [
    makeWrapper
    scdoc
  ];

  buildInputs = [
    bashNonInteractive
  ];

  buildFlags = [ "man" ];

  installFlags = [ "prefix=${placeholder "out"}" ];

  postInstall = ''
    install -Dm644 LICENSE "$out/share/licenses/tunet-bash/LICENSE"
    wrapProgram "$out/bin/tunet-bash" \
      --prefix PATH : "${lib.makeBinPath runtimeInputs}"
  ''
  + lib.optionalString stdenvNoCC.hostPlatform.isLinux ''
    unitDir="$out/lib/systemd/system"
    install -Dm644 -t "$unitDir" systemd/tunet-bash.{service,timer}
    substituteInPlace "$unitDir/tunet-bash.service" \
      --replace-fail /usr/bin/tunet-bash "$out/bin/tunet-bash"
  '';

  meta = {
    description = "Tsinghua University network authentication script";
    homepage = "https://github.com/adamanteye/tunet-bash";
    changelog = "https://github.com/adamanteye/tunet-bash/blob/${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "tunet-bash";
    platforms = lib.platforms.unix;
  };
})
