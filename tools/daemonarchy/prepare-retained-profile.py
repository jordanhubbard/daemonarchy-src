#!/usr/bin/env python3
# SPDX-License-Identifier: BSD-2-Clause
"""Prepare exact retained metadata from reviewed native inputs; grant no execution."""
import argparse
from dataclasses import replace
import hashlib
import json
from pathlib import Path

from literate_ai.adapters.component_lock_application import project_component_roots
from literate_ai.adapters.locked_generation_authority import FilesystemLockedGenerationAuthorityReader
from literate_ai.adapters.retained_project_inputs import discover_retained_project_inputs
from literate_ai.cli.dispatch import _parser
from literate_ai.cli.execution_workers import select_execution_worker
from literate_ai.contracts import ContentIdentity, canonical_json_bytes
from literate_ai.contracts.retained_component_ownership import RetainedComponentOwner
from literate_ai.contracts.retained_project import RetainedProjectLimits, RetainedProjectTreePolicy
from literate_ai.contracts.retained_project_acceptance import RetainedProjectAcceptancePolicy
from literate_ai.contracts.retained_project_lifecycle import RetainedProjectAction, RetainedProjectProfile
from literate_ai.contracts.retained_project_tests import RetainedProjectExpectedCase, RetainedProjectTestPolicy
from literate_ai.projects import LoadedProject, ProjectConfigurationStore

PREFIX = 'tools/daemonarchy/retained'


def digest(path):
    return ContentIdentity.parse_uri('sha256:' + hashlib.sha256(path.read_bytes()).hexdigest())


def secondary_identity(name):
    """Observe an existing account; profile preparation never creates one."""
    if 'secondary_access' not in RetainedProjectProfile.__dataclass_fields__:
        raise ValueError('secondary profiles require a framework with enforcing secondary access')
    import os
    import pwd
    from literate_ai.contracts.retained_test_identity import RetainedSecondaryTestIdentity
    from literate_ai.adapters.retained_test_identity import require_current_secondary_test_identity
    account = pwd.getpwnam(name)
    reviewed = RetainedSecondaryTestIdentity(name, account.pw_uid, account.pw_gid,
        tuple(sorted(set(os.getgrouplist(name, account.pw_gid)))))
    return require_current_secondary_test_identity(reviewed)


def acceptance_document(root, unit_packages):
    # The installed retained verifier reads this canonical, withheld location.
    # Selecting a different digest while leaving it unchanged must fail.
    path = root/'verification/retained-project-acceptance.json'
    policy = RetainedProjectAcceptancePolicy.from_dict(json.loads(path.read_bytes()))
    counts = {name: sum(c.action_id == name for c in policy.cases)
              for name in {c.action_id for c in policy.cases}}
    expected = {'accept-truncate':11, 'accept-parser':160} if unit_packages else {'accept-truncate':11}
    if counts != expected:
        raise ValueError('select the matching canonical withheld policy explicitly with '
                         'prepare-unit-packages.py --bind-policies' +
                         (' --unit-acceptance' if unit_packages else ''))
    return path, policy


def discover_selected_inputs(root, selected, limits, *, unit_packages):
    # The lifecycle also uses this declared capability when capturing exports.
    # Source/build packages preserve closed links and physical hard-link groups.
    return discover_retained_project_inputs(root, selected, limits,
        allow_internal_symlinks=True,
        tree_policy=RetainedProjectTreePolicy() if unit_packages else None)


def lifecycle_actions(machine_arch, secondary, inventory, acceptance, unit_packages, ownership_path):
    """Order every build producer before original tests, docs and acceptance."""
    def action(name, stage, requires, items, outputs):
        command = ( '-B', '{input_root}/tools/daemonarchy/retained-source-stage.py',
                    {'build':'build','test':'tests','docs':'docs','accept':'accept'}[stage],
                    '--inputs', '{input_root}', '--objects', '{object_root}', '--outputs', '{output_root}',
                    '--machine-arch', machine_arch)
        if secondary is not None:
            command += ('--runtime-view', '{secondary_view:runtime}',
                        '--product-view', '{secondary_view:products}',
                        '--fixture-view', '{secondary_fixture:work}',
                        '--secondary-user', '{secondary_account}')
        return RetainedProjectAction(name, stage, 'python', command, requires, items, outputs, 300)
    actions = [action('build-original','build',(),('parser-library','truncate-utility','original-test-programs','public-header'),('products',))]
    if unit_packages:
        actions.append(RetainedProjectAction('stage-package-inputs','build','python',
            ('-B','{input_root}/tools/daemonarchy/package-source-stage.py',
             '--inputs','{input_root}','--objects','{object_root}','--outputs','{output_root}',
             '--source-ownership','{input_root}/'+ownership_path,
             '--machine-arch',machine_arch),('build-original',),
            ('five-source-build-units','four-independent-parser-consumers'),('source-build','verification'),300))
    build_requires = tuple(a.action_id for a in actions)
    actions.extend((
        action('docs-original','docs',build_requires,('truncate-manual','parser-manual'),('documentation',)),
        action('original-tests','test',build_requires,tuple(c['id'] for c in inventory['cases']),('original-tests.json',))))
    actions.append(action('accept-truncate','accept',build_requires+('docs-original','original-tests'),
        tuple(c.case_id for c in acceptance.cases if c.action_id == 'accept-truncate'),()))
    if unit_packages:
        actions.append(action('accept-parser','accept',('stage-package-inputs','original-tests','accept-truncate'),
            tuple(c.case_id for c in acceptance.cases if c.action_id == 'accept-parser'),()))
    return tuple(actions)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--project', type=Path, default=Path.cwd())
    parser.add_argument('--name', required=True)
    parser.add_argument('--machine-arch', choices=('amd64', 'aarch64'), default='amd64')
    parser.add_argument('--secondary-account', help='existing reviewed nonroot test account')
    parser.add_argument('--unit-packages', action='store_true',
                        help='stage all five source/build payloads and canonical parser checks')
    args = parser.parse_args()
    if not args.name or any(c not in 'abcdefghijklmnopqrstuvwxyz0123456789-' for c in args.name):
        raise ValueError('profile name must be a short lowercase identifier')
    account = secondary_identity(args.secondary_account) if args.secondary_account is not None else None
    root = args.project.resolve(strict=True)
    snapshot = ProjectConfigurationStore.discover(root)
    if snapshot.root != root:
        raise ValueError('profile must select the project root')
    project = LoadedProject(root, snapshot.definition)
    acceptance_path, acceptance = acceptance_document(root, args.unit_packages)
    destination = root / PREFIX / 'generated' / args.name
    destination.mkdir(parents=True)
    profile_path = destination / 'profile.json'
    policy_path = destination / 'test-policy.json'
    inventory = json.loads((root / PREFIX / 'original-cases.json').read_bytes())
    test_policy = RetainedProjectTestPolicy(project.definition.test_receipt_policy.identity,
        tuple(RetainedProjectExpectedCase(c['id'], 'original-tests') for c in inventory['cases']),
        (('original-tests', 'original-tests.json'),))
    policy_path.write_bytes(canonical_json_bytes(test_policy.to_dict()))
    bootstrap = PREFIX + '/bootstrap'
    tools = tuple((name, bootstrap + '/tree/' + path, digest(root / bootstrap / 'tree' / path))
                  for name, path in [('python', 'usr/local/bin/python3.12'), ('make', 'usr/bin/make'),
                                     ('shell', 'bin/sh'), ('compiler', 'usr/bin/cc'),
                                     ('kyua', 'usr/bin/kyua'), ('atf-shell', 'usr/libexec/atf-sh'),
                                     ('linker', 'usr/bin/ld.lld')])
    selected = {bootstrap: ('toolchain', 'native-bootstrap'),
                'share/mk': ('build-definition', 'native-build-support'),
                'literate.release.json': ('release-policy', 'native-build-support'),
                policy_path.relative_to(root).as_posix(): ('test-policy', 'native-build-support'),
                'tools/daemonarchy/prepare-retained-profile.py': ('build-definition', 'native-build-support'),
                'tools/daemonarchy/inventory-bootstrap.py': ('build-definition', 'native-build-support'),
                'tools/daemonarchy/capture-seed.py': ('build-definition', 'native-build-support'),
                'tools/daemonarchy/retained-source-stage.py': ('build-definition', 'native-build-support'),
                'tools/daemonarchy/retained/original-cases.json': ('test-definition', 'native-build-support'),
                'tools/daemonarchy/report-kyua.py': ('test-definition', 'native-build-support'),
                'tools/daemonarchy/retained/bootstrap-selection.json': ('build-definition', 'native-build-support'),
                'lib/libutil/libutil.h': ('source', 'libutil-header'),
                'lib/libutil/expand_number.c': ('source', 'expand-number'),
                'lib/libutil/expand_number.3': ('docs-definition', 'expand-number'),
                'lib/libutil/tests/expand_number_test.c': ('test-definition', 'expand-number'),
                'usr.bin/truncate/truncate.c': ('source', 'truncate'),
                'usr.bin/truncate/truncate.1': ('docs-definition', 'truncate'),
                'usr.bin/truncate/tests/truncate_test.sh': ('test-definition', 'truncate')}
    ownership_path = destination / 'source-ownership.json'
    if args.unit_packages:
        for name in ('prepare-unit-packages.py', 'package-source-stage.py', 'retained/parser-consumer.c'):
            selected['tools/daemonarchy/'+name] = ('build-definition', 'native-build-support')
        selected[ownership_path.relative_to(root).as_posix()] = ('build-definition', 'native-build-support')
    for name in ('sys/conf/newvers.sh', 'sys/sys/param.h', 'COPYRIGHT',
                 'share/examples/etc/bsd-style-copyright'):
        selected[name] = ('build-definition', 'native-build-support')
    for name in ('lib/Makefile.inc', 'lib/libutil/Makefile', 'lib/libutil/Makefile.inc',
                 'lib/libutil/tests/Makefile', 'usr.bin/Makefile.inc', 'usr.bin/truncate/Makefile',
                 'usr.bin/truncate/Makefile.inc', 'usr.bin/truncate/tests/Makefile'):
        if (root / name).is_file():
            selected[name] = ('build-definition', 'native-build-support')
    component_directories = {path.name: path for path in project_component_roots(project)}
    for owner in sorted({name for _role, name in selected.values()}):
        metadata = component_directories[owner]
        selected[metadata.relative_to(root).as_posix()] = ('build-definition', owner)
    if args.unit_packages:
        # ABI derivation is a separate explicit authoring step, followed by lock.
        # Profile preparation must never silently rewrite locked specifications.
        from importlib.util import module_from_spec, spec_from_file_location
        specification = spec_from_file_location('unit_intent', root/'tools/daemonarchy/prepare-unit-packages.py')
        preparation = module_from_spec(specification)
        specification.loader.exec_module(preparation)
        expected = preparation.package_requests('FreeBSD:16:'+args.machine_arch)
        for owner, request in expected.items():
            if json.loads((component_directories[owner]/'unit.package-unit.json').read_bytes()) != request:
                raise ValueError('package declarations differ from the selected native ABI; prepare and lock explicitly')
        # This map contains paths/owners only, so describing itself and the
        # profile creates no content-identity cycle. The framework separately
        # binds the actual bytes and canonical Component ownership.
        package_selected = {**selected,
            profile_path.relative_to(root).as_posix(): ('build-definition','native-build-support')}
        ownership_path.write_text(json.dumps({k:v[1] for k,v in sorted(package_selected.items())},indent=2)+'\n')
        ownership_path.chmod(0o644)
    limits = RetainedProjectLimits(12000, 128 * 1024 * 1024, 512 * 1024 * 1024)
    initial = discover_selected_inputs(root, {k:v[0] for k,v in selected.items()},
                                      limits, unit_packages=args.unit_packages)
    arguments = _parser().parse_args(['build', '--project', str(root), '--target', 'freebsd'])
    worker = select_execution_worker(arguments, project_root=root, target_profile='freebsd').worker
    secondary = None
    if account is not None:
        from literate_ai.contracts.retained_secondary_access import RetainedReadOnlyView, RetainedSecondaryAccessPolicy
        secondary = RetainedSecondaryAccessPolicy(worker.identity, account, ('original-tests',),
            (RetainedReadOnlyView('runtime', 'inputs', bootstrap+'/tree'),
             RetainedReadOnlyView('products', 'exports', 'products')), ('work',))
    actions = lifecycle_actions(args.machine_arch, secondary, inventory, acceptance,
                                args.unit_packages, ownership_path.relative_to(root).as_posix())
    package_inventory = ('products/bin/truncate','products/lib/libdaemonarchy_expand_number_pie.a',
                         'products/include/libutil.h','documentation')
    if args.unit_packages:
        package_inventory += ('source-build','verification/parser')
        policy_path.chmod(0o644)
    profile = RetainedProjectProfile('freebsd', worker.identity,
        initial.role_identity({'sdk','toolchain'}), initial.role_identity({'dependency'}),
        digest(policy_path), digest(root/'literate.release.json'), tools,
        tuple(actions), package_inventory, digest(acceptance_path),
        (bootstrap+'/tree/lib',bootstrap+'/tree/usr/lib',bootstrap+'/tree/usr/local/lib'),
        ('products/bin',),
        **({'secondary_access': secondary} if secondary is not None else {}))
    profile_path.write_bytes(canonical_json_bytes(profile.to_dict()))
    if args.unit_packages:
        profile_path.chmod(0o644)
    selected[profile_path.relative_to(root).as_posix()] = ('build-definition','native-build-support')
    manifest = discover_selected_inputs(root, {k:v[0] for k,v in selected.items()},
                                       limits, unit_packages=args.unit_packages)
    catalog = FilesystemLockedGenerationAuthorityReader().load_catalog(project_component_roots(project)[0])
    authorings = {a.coordinate.name:a for a in catalog.authorings}
    owners = tuple(RetainedComponentOwner(prefix, authorings[name].coordinate, authorings[name].identity)
                   for prefix,(_role,name) in sorted(selected.items()))
    manifest = replace(manifest,component_ownership=owners)
    catalog.require_unchanged()
    path = destination/'manifest.json'
    path.write_bytes(canonical_json_bytes(manifest.to_dict()))
    print(json.dumps({'schema':'daemonarchy/native-profile-preparation@1',
          'machine_arch':args.machine_arch,
          'unit_packages':args.unit_packages,
          'independent_cases':len(acceptance.cases),
          'profile':profile_path.relative_to(root).as_posix(), 'manifest':path.relative_to(root).as_posix(),
          'members':len(manifest.members),'canonical_owners':len({o.component.uri for o in owners}),
          'manifest_identity':manifest.identity.uri,'execution_authorized':False,'admitted':False}))


if __name__ == '__main__':
    main()
