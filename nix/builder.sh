# Builder of a nix_install package, run by the host static /rescue/sh with only /rescue as PATH.
set -e
PATH=$rescue
mkdir -p $out/nix-support
cp $manifest $out/nix-support/install-manifest
echo $requires > $out/nix-support/requires
while read -r k a b c; do
  case $k in
  f) mkdir -p $out/${c%/*}; cp $files/$c $out/$c; chmod $a $out/$c ;;
  h) mkdir -p $out/${a%/*}; ln -f $out/$b $out/$a ;;
  s) mkdir -p $out/${a%/*}; ln -s $b $out/$a ;;
  esac
done < $manifest
