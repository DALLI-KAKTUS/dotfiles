{
  fetchurl,
  runCommand,
}: let
  # only these families; nixpkgs' google-fonts would download the whole ~1 GB repository
  base = "https://raw.githubusercontent.com/google/fonts/5174b3333331c966c38f4355d50b03ca1c1df2f9/ofl";
  font = family: file: hash: licenseHash: {
    inherit family file;
    ttf = fetchurl {
      name = "${family}.ttf";
      url = "${base}/${family}/${file}";
      inherit hash;
    };
    license = fetchurl {
      name = "${family}-OFL.txt";
      url = "${base}/${family}/OFL.txt";
      hash = licenseHash;
    };
  };
  fonts = [
    (font "audiowide" "Audiowide-Regular.ttf" "sha256-x8DysPb62MYj4xdyznn5Sk7bkyH/zp/Ol46oktIK5zA=" "sha256-T+AbE/+0H6qPAw2EhDqV2rMnkt/uynwHKrv9P01olq0=")
    (font "megrim" "Megrim.ttf" "sha256-iNMFRKYxIasCH0z2D1clfIHKrt3usutNbsGmAK53nP0=" "sha256-NuLx3ryXeLrHn6waDLWl71HBAvALWO99igUyQUS2gWY=")
    (font "manrope" "Manrope%5Bwght%5D.ttf" "sha256-0GOb5F0K8255gXJBnXvRc8S9Tynit2y7adsdEb+LCkA=" "sha256-4BtjcnLgy9+yQBhN2Y6lzGcVVtmJTa4maNkqsskGeHw=")
  ];
in
  runCommand "desktop-fonts" {} (builtins.concatStringsSep "\n" (map (f: ''
      install -Dm444 ${f.ttf} "$out/share/fonts/truetype/${f.family}.ttf"
      install -Dm444 ${f.license} "$out/share/licenses/${f.family}/OFL.txt"
    '')
    fonts))
