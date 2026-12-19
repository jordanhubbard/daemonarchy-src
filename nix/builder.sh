# Builder of a nix_install package, run by the host static /rescue/sh with only /rescue as PATH.
set -e
PATH=$rescue
mkdir -p $out/nix-support
cp $manifest $out/nix-support/install-manifest
echo $requires > $out/nix-support/requires
tar -xf $files -C $out
while read -r k a b c; do
  case $k in
  h) mkdir -p $out/${a%/*}; ln -f $out/$b $out/$a ;;
  s) mkdir -p $out/${a%/*}; ln -sf $b $out/$a ;;
  esac
done < $manifest
