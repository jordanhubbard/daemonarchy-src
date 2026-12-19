"""One Nix package per src component, laid out as the component's `make install` lays it out (NIX-004).

nix_install gathers the Bazel outputs of one directory of the tree into
    <name>/files/<DESTDIR-relative path>   the files, man pages gzip -cn'd as bsd.man.mk does
    <name>/files.tar                       the same files as one tar (store modes), which the derivation unpacks
    <name>/install.list                    f <store mode> <real mode> <dest> | h <dest> <target> | s <dest> <target>
    <name>/default.nix                     the derivation: `{ deps ? [] }: derivation { ... }`
    <name>/needs.txt                       DT_NEEDED sonames of every ELF file installed
    <name>/provides.txt                    sonames of the shared objects installed
    <name>/dropped.txt                     links (LINKS, MLINKS) left out because the file they point to is not installed
The package has the same layout under $out as DESTDIR has after `make install`. The Nix store cannot hold setuid or
group/other-writable files, so the store mode is the real mode & 0555 and the real mode stays in
$out/nix-support/install-manifest for whatever installs the package. Links are hard (LINKS, MLINKS) or symbolic
(SYMLINKS, the lib<name>.so development links), as bsd.links.mk and bsd.lib.mk make them.

nix_world_index reads needs.txt and provides.txt of all packages and writes world.nix, an attribute set with every
package, each given the packages that provide the shared objects it needs: the run-time closure is computed from the
ELF files, not declared. Sonames no package provides are listed in world.unresolved.
"""

NixPkgInfo = provider(fields = ["pname", "needs", "provides"], doc = "Closure inputs of one nix_install package.")

def _mode_store(mode):
    # mode is an octal string; keep rwx for the owner and r-x for group and other, drop setuid/setgid/sticky.
    m = int(mode, 8)
    m = (m & 448) | (m & 45)  # 0o700 | 0o055
    return "0" + str(m // 64) + str((m // 8) % 8) + str(m % 8)

def _nix_install_impl(ctx):
    d = ctx.label.name
    tree = ctx.actions.declare_directory(d + "/files")
    tarball = ctx.actions.declare_file(d + "/files.tar")
    needs = ctx.actions.declare_file(d + "/needs.txt")
    provides = ctx.actions.declare_file(d + "/provides.txt")
    manifest = ctx.actions.declare_file(d + "/install.list")
    stage = ctx.actions.declare_file(d + "/stage.list")
    rows = []  # install.list
    stg = []  # stage.list: kind <TAB> source <TAB> dest
    inputs = []
    sonames = []
    seen = {}
    for target, spec in ctx.attr.files.items():
        parts = spec.split(":")
        dir = parts[0]
        mode = parts[1] if len(parts) > 1 else "444"
        for f in target[DefaultInfo].files.to_list():
            name = ctx.attr.renames.get(f.basename, f.basename)
            dest = dir + "/" + name
            if dest in seen:
                fail("%s: %s installed twice" % (ctx.label, dest))
            seen[dest] = True
            inputs.append(f)
            stg.append("cp\t%s\t%s\t%s" % (f.path, dest, _mode_store(mode)))
            rows.append("f %s %s %s" % (_mode_store(mode), mode, dest))
            if ".so." in name:
                sonames.append(name)
    if ctx.attr.tests:  # a tests directory: the :install files of atf_tests, data and Kyuafile 0444, programs and scripts 0555
        datas = {f.path: True for f in ctx.attr.tests_data[DefaultInfo].files.to_list()} if ctx.attr.tests_data else {}
        for f in ctx.attr.tests[DefaultInfo].files.to_list():
            mode = "444" if (f.path in datas or f.basename == "Kyuafile") else "555"
            dest = ctx.attr.tests_dir + "/" + f.basename
            if dest in seen:
                continue
            seen[dest] = True
            inputs.append(f)
            stg.append("cp\t%s\t%s\t%s" % (f.path, dest, _mode_store(mode)))
            rows.append("f %s %s %s" % (_mode_store(mode), mode, dest))
    for target in ctx.attr.man:
        for f in target[DefaultInfo].files.to_list():
            nm = ctx.attr.renames.get(f.basename, f.basename)
            sec = nm.rpartition(".")[2]
            dest = "usr/share/man/man%s/%s.gz" % (sec, nm)
            if dest in seen:
                fail("%s: %s installed twice" % (ctx.label, dest))
            seen[dest] = True
            inputs.append(f)
            stg.append("gz\t%s\t%s\t0444" % (f.path, dest))
            rows.append("f 0444 0444 " + dest)
    has_tree = ctx.attr.tests_tree != None
    if has_tree:
        for f in ctx.attr.tests_tree[DefaultInfo].files.to_list():
            inputs.append(f)
            stg.append("tree\t%s\t%s\t0" % (f.path, ctx.attr.tests_dir))
    dropped = []
    for pair in ctx.attr.mlinks:  # "a.1 b.1": b.1 is a hard link to a.1, in the directory of its own section
        s, t = pair.split(" ")
        src = "usr/share/man/man%s/%s.gz" % (s.rpartition(".")[2], s)
        dst = "usr/share/man/man%s/%s.gz" % (t.rpartition(".")[2], t)
        if src in seen:
            seen[dst] = True
            rows.append("h %s %s" % (dst, src))
        else:
            dropped.append("mlink %s: %s is not installed" % (dst, src))
    for pair in ctx.attr.links:  # "dest:target" hard link, both DESTDIR-relative
        t, s = pair.split(":")
        if s in seen:
            seen[t] = True
            rows.append("h %s %s" % (t, s))
        else:
            dropped.append("link %s: %s is not installed" % (t, s))
    for pair in ctx.attr.symlinks:  # "dest:target" symbolic link, target as written
        t, s = pair.split(":")
        if t in seen:  # a later SYMLINKS entry for the same path replaces the earlier one
            rows = [r for r in rows if not r.startswith("s %s " % t)]
        seen[t] = True
        rows.append("s %s %s" % (t, s))
    dropped_file = ctx.actions.declare_file(d + "/dropped.txt")
    ctx.actions.write(dropped_file, "".join([x + "\n" for x in dropped]))
    if has_tree:
        manifest_static = ctx.actions.declare_file(d + "/install.list.static")
        ctx.actions.write(manifest_static, "\n".join(rows) + "\n")
        inputs.append(manifest_static)
    else:
        manifest_static = None
        ctx.actions.write(manifest, "\n".join(rows) + "\n")
    ctx.actions.write(stage, "\n".join(stg) + "\n")
    ctx.actions.write(provides, "".join([s + "\n" for s in sorted(sonames)]))
    ctx.actions.run_shell(
        inputs = inputs + [stage],
        outputs = [tree, needs, tarball] + ([manifest] if has_tree else []),
        mnemonic = "NixStage",
        progress_message = "Staging Nix package %s" % ctx.attr.pname,
        command = """set -e
T="$1"; mkdir -p "$T"; : > "$2"
M="$5"; [ -z "$M" ] || cat "$6" > "$M"
while IFS="$(printf '\\t')" read -r kind src dest mode; do
  [ -n "$kind" ] || continue
  if [ "$kind" = tree ]; then
    # a directory artifact: the files and symlinks under it are the package's, listed into install.list as they are found
    # Bazel shows a directory artifact to an action as symlinks to its files: those are copied, a relative symlink is a symlink of the package
    mkdir -p "$T/$dest"
    (cd "$src" && find . \\( -type f -o -type l \\) | sort) | while read -r f; do
      f="${f#./}"; mkdir -p "$T/$dest/$(dirname "$f")"
      if [ -L "$src/$f" ]; then
        tg=$(readlink "$src/$f")
        case "$tg" in /*) ;; *) ln -s "$tg" "$T/$dest/$f"; echo "s $dest/$f $tg" >> "$M"; continue ;; esac
      fi
      cp -L "$src/$f" "$T/$dest/$f"; chmod u+w "$T/$dest/$f"
      readelf -d "$T/$dest/$f" 2>/dev/null | awk '/\\(NEEDED\\)/ { gsub(/[][]/, "", $NF); print $NF }' >> "$2" || true
      m=$(stat -L -f %Lp "$src/$f" 2>/dev/null || stat -L -c %a "$src/$f")
      # Bazel makes every output 0555: what is neither an ELF file nor a script is data (bsd.test.mk: 0444)
      if ! readelf -h "$src/$f" >/dev/null 2>&1 && [ "$(head -c 2 "$src/$f")" != "#!" ]; then m=444; fi
      sm=$(printf '%o' $(( (0$m & 0700) | (0$m & 055) )))
      echo "f 0$sm $m $dest/$f" >> "$M"
      chmod "$sm" "$T/$dest/$f"
    done
    continue
  fi
  mkdir -p "$T/$(dirname "$dest")"
  if [ "$kind" = gz ]; then gzip -cn9 "$src" > "$T/$dest"; else cp "$src" "$T/$dest"; fi
  chmod u+w "$T/$dest"
  readelf -d "$T/$dest" 2>/dev/null | awk '/\\(NEEDED\\)/ { gsub(/[][]/, "", $NF); print $NF }' >> "$2" || true
  chmod "$mode" "$T/$dest"
done < "$3"
sort -u "$2" > "$2.t" && mv "$2.t" "$2"
# the files as one tar, which is what the derivation imports into the store: fixed owner and times, sorted
TAR="$(pwd)/$4"
(cd "$T" && find . -type f | sort > "$TAR.list" && { find . -type f -exec touch -t 197001010000 {} + 2>/dev/null || true; } && tar -cf "$TAR" --uid 0 --gid 0 --uname "" --gname "" -T "$TAR.list") || exit 1
rm -f "$TAR.list"
""",
        arguments = [tree.path, needs.path, stage.path, tarball.path, manifest.path if has_tree else "", manifest_static.path if has_tree else ""],
    )
    builder = ctx.actions.declare_file(d + "/builder.sh")
    ctx.actions.expand_template(template = ctx.file._builder, output = builder, substitutions = {})
    nix = ctx.actions.declare_file(d + "/default.nix")
    ctx.actions.expand_template(
        template = ctx.file._template,
        output = nix,
        substitutions = {
            "@PNAME@": ctx.attr.pname,
            "@VERSION@": ctx.attr.version,
            "@SYSTEM@": ctx.attr.system,
        },
    )
    return [
        DefaultInfo(files = depset([tree, tarball, needs, provides, manifest, stage, builder, nix, dropped_file])),
        NixPkgInfo(pname = ctx.attr.pname, needs = needs, provides = provides),
    ]

nix_install = rule(
    implementation = _nix_install_impl,
    attrs = {
        "pname": attr.string(mandatory = True),
        "version": attr.string(default = "0"),
        "system": attr.string(default = "x86_64-freebsd", doc = "Nix system: x86_64-freebsd or aarch64-freebsd."),
        "files": attr.label_keyed_string_dict(allow_files = True, doc = "Target -> 'dir[:mode]' (DESTDIR-relative dir, octal mode, default 444). Every file of the target goes there under its own name."),
        "tests": attr.label(doc = "The :install group of an atf_tests directory."),
        "tests_data": attr.label(doc = "Its :data group."),
        "tests_tree": attr.label(doc = "The tests_tree directory artifact of a tests directory (build/ltest.bzl); its files are listed when it is staged."),
        "tests_dir": attr.string(doc = "DESTDIR-relative testsdir."),
        "renames": attr.string_dict(doc = "Basename of a built file -> name it is installed under (PROGNAME)."),
        "man": attr.label_list(allow_files = True, doc = "Man pages, installed gzip'd in usr/share/man/man<section>."),
        "mlinks": attr.string_list(doc = "MLINKS pairs 'a.1 b.1'."),
        "links": attr.string_list(doc = "LINKS as 'dest:target', both DESTDIR-relative (hard links)."),
        "symlinks": attr.string_list(doc = "SYMLINKS as 'dest:target', target as written."),
        "_template": attr.label(default = "//nix:install.nix.tpl", allow_single_file = True),
        "_builder": attr.label(default = "//nix:builder.sh", allow_single_file = True),
    },
)

def _index_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".nix")
    unres = ctx.actions.declare_file(ctx.label.name + ".unresolved")
    rows = []
    inputs = []
    for p in ctx.attr.pkgs:
        i = p[NixPkgInfo]
        rows.append("%s\t%s\t%s\t%s" % (i.pname, p.label.name, i.provides.path, i.needs.path))
        inputs += [i.provides, i.needs]
    list_file = ctx.actions.declare_file(ctx.label.name + ".list")
    ctx.actions.write(list_file, "\n".join(rows) + "\n")
    ctx.actions.run_shell(
        inputs = inputs + [list_file],
        outputs = [out, unres],
        mnemonic = "NixIndex",
        command = """set -e
L="$1"; O="$2"; U="$3"
: > "$U"
# soname -> package
while IFS="$(printf '\\t')" read -r pn dir prov need; do
  while read -r so; do [ -n "$so" ] && printf '%s\\t%s\\n' "$so" "$pn"; done < "$prov"
done < "$L" | sort > "$O.prov"
echo '# Generated by //nix:install.bzl. Every package of the tree; deps come from the DT_NEEDED entries of the installed ELF files.' > "$O"
echo '{ system ? builtins.currentSystem }:' >> "$O"
echo 'let rescue = builtins.path { path = /rescue; name = "rescue"; }; self = {' >> "$O"
while IFS="$(printf '\\t')" read -r pn dir prov need; do
  deps=""
  while read -r so; do
    [ -n "$so" ] || continue
    p=$(awk -F'\\t' -v s="$so" '$1 == s { print $2; exit }' "$O.prov")
    if [ -z "$p" ]; then printf '%s\\t%s\\n' "$pn" "$so" >> "$U"
    elif [ "$p" != "$pn" ]; then deps="$deps self.\\"$p\\""; fi
  done < "$need"
  echo "  \\"$pn\\" = import ./$dir { inherit rescue; deps = [$deps ]; };" >> "$O"
done < "$L"
echo '}; in self' >> "$O"
sort -u "$U" -o "$U"
rm -f "$O.prov"
""",
        arguments = [list_file.path, out.path, unres.path],
    )
    return [DefaultInfo(files = depset([out, unres, list_file]))]

nix_world_index = rule(
    implementation = _index_impl,
    attrs = {"pkgs": attr.label_list(providers = [NixPkgInfo])},
)
