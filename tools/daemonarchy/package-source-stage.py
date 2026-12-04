#!/usr/bin/env python3
# SPDX-License-Identifier: BSD-2-Clause
"""Stage exact source/build inputs and independent parser probes; award no admission."""
import argparse
import importlib.util
import json
import os
from pathlib import Path, PurePosixPath
import shutil
import stat
import subprocess

UNITS = frozenset(('native-bootstrap','native-build-support','libutil-header','expand-number','truncate'))


def source_members(inputs, ownership):
    if type(ownership) is not dict or not ownership:
        raise ValueError('explicit source ownership is required')
    prefixes = {}
    for prefix, owner in ownership.items():
        path = PurePosixPath(prefix)
        if (not prefix or not path.parts or path.is_absolute() or '..' in path.parts or str(path) != prefix
                or '.' in path.parts or owner not in UNITS):
            raise ValueError('invalid source ownership prefix or unit')
        if not (inputs/prefix).exists() or (inputs/prefix).is_symlink():
            raise ValueError('selected source prefix is missing or linked')
        prefixes[path.parts] = owner
    rows, used, physical = [], set(), {}
    for source in sorted(inputs.rglob('*')):
        mode = source.lstat().st_mode
        if stat.S_ISDIR(mode):
            continue
        linked = stat.S_ISLNK(mode)
        if not linked and (not stat.S_ISREG(mode) or stat.S_IMODE(mode) not in (0o444, 0o555, 0o644, 0o755)):
            raise ValueError('unit source payload requires reviewed regular files and modes')
        relative = source.relative_to(inputs)
        matches = [prefix for prefix in prefixes if relative.parts[:len(prefix)] == prefix]
        if not matches:
            raise ValueError('source payload has no declared owner')
        selected = max(matches, key=len)
        identity = (source.lstat().st_dev, source.lstat().st_ino)
        if not linked:
            previous = physical.setdefault(identity, prefixes[selected])
            if previous != prefixes[selected]:
                raise ValueError('cross-unit source hard links require an explicit tree-link design')
        if linked:
            text = os.readlink(source)
            if not text or PurePosixPath(text).is_absolute():
                raise ValueError('unit source links must retain closed relative target text')
            resolved = source.resolve(strict=True)
            if not resolved.is_relative_to(inputs) or not resolved.is_file():
                raise ValueError('unit source link leaves the selected source tree')
            target_parts = resolved.relative_to(inputs).parts
            targets = [prefix for prefix in prefixes if target_parts[:len(prefix)] == prefix]
            if not targets or prefixes[max(targets, key=len)] != prefixes[selected]:
                raise ValueError('cross-unit source links require an explicit tree-link design')
        used.add(selected)
        rows.append((source, relative, prefixes[selected]))
    if used != set(prefixes) or {owner for _, _, owner in rows} != UNITS:
        raise ValueError('source ownership has an unused prefix or unit')
    return rows


def stage_sources(inputs, outputs, ownership):
    rows = source_members(inputs, ownership)  # Validate completely before creating exports.
    target = outputs/'source-build'
    target.mkdir(mode=0o755)
    target.chmod(0o755)
    physical = {}
    for source, relative, owner in rows:
        destination = target/owner/relative
        destination.parent.mkdir(parents=True,exist_ok=True)
        # These are newly owned output paths; never change input/private backing roots.
        current = destination.parent
        while current != target:
            current.chmod(0o755)
            current = current.parent
        metadata = source.lstat()
        identity = (metadata.st_dev, metadata.st_ino)
        if stat.S_ISREG(metadata.st_mode) and identity in physical:
            os.link(physical[identity], destination)
        else:
            shutil.copy2(source,destination,follow_symlinks=False)
            if stat.S_ISREG(metadata.st_mode):
                # Genuine retained snapshots remove write bits. Reconstruct
                # their reviewed 0644/0755 logical modes only on the new copy;
                # captured input permissions and private roots stay unchanged.
                destination.chmod(stat.S_IMODE(metadata.st_mode) | 0o200)
                physical[identity] = destination
    return len(rows)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--inputs',type=Path,required=True)
    parser.add_argument('--objects',type=Path,required=True)
    parser.add_argument('--outputs',type=Path,required=True)
    parser.add_argument('--source-ownership',type=Path,required=True)
    parser.add_argument('--machine-arch',choices=('amd64','aarch64'),required=True)
    args=parser.parse_args()
    inputs,objects,outputs=(p.resolve(strict=True) for p in (args.inputs,args.objects,args.outputs))
    if any(a.is_relative_to(b) or b.is_relative_to(a) for a,b in ((inputs,outputs),(inputs,objects),(objects,outputs))):
        raise ValueError('source, objects and output roots must be disjoint')
    ownership_path=args.source_ownership.resolve(strict=True)
    if args.source_ownership.is_symlink() or not ownership_path.is_relative_to(inputs):
        raise ValueError('source ownership must be captured inside the selected inputs')
    ownership=json.loads(ownership_path.read_bytes())
    count=stage_sources(inputs,outputs,ownership)
    spec=importlib.util.spec_from_file_location('original_stage',inputs/'tools/daemonarchy/retained-source-stage.py')
    stage=importlib.util.module_from_spec(spec);spec.loader.exec_module(stage)
    seed=inputs/'tools/daemonarchy/retained/bootstrap/tree';products=outputs/'products'
    compiler=[seed/'usr/bin/cc','--sysroot='+str(seed),'-resource-dir='+str(seed/'usr/lib/clang/21'),'-B'+str(seed/'usr/bin')]
    plan=subprocess.run([str(v) for v in compiler+['-###','-x','c','/dev/null','-o',str(objects/'parser-link-selection')]],capture_output=True,text=True,check=True,timeout=30)
    stage.require_linker_listing(plan.stderr,seed/'usr/bin/ld.lld')
    stage.require_compiler_target_listing(plan.stderr,args.machine_arch)
    archive=products/'lib/libdaemonarchy_expand_number_pie.a'
    if archive.read_bytes()[:8]!=b'!<arch>\n':
        raise ValueError('selected parser product is not a native archive')
    destination=outputs/'verification/parser';stage.product_directory(destination)
    common=compiler+['-std=c11','-O1','-g0','-Werror','-Wall','-Wextra','-nostdinc',
        '-I'+str(products/'include'),'-isystem',str(seed/'usr/lib/clang/21/include'),'-isystem',str(seed/'usr/include')]
    for unsigned in (False,True):
        for generic in (False,True):
            name=('unsigned' if unsigned else 'signed')+('-generic' if generic else '-direct')
            stage.run(common+['-DPARSER_UNSIGNED='+str(int(unsigned)),'-DPARSER_GENERIC='+str(int(generic)),
                str(inputs/'tools/daemonarchy/retained/parser-consumer.c'),str(archive),'-fuse-ld=lld','-o',str(destination/name)])
    print(json.dumps(dict(source_build_files=count,independent_consumers=4,SDK_admitted=False,package_qualified=False,release_authorized=False)))


if __name__=='__main__':
    main()
