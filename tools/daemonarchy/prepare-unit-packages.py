#!/usr/bin/env python3
# SPDX-License-Identifier: BSD-2-Clause
"""Derive exact native unit intent for an explicitly selected ABI; grant no execution.

Run the normal public lock command afterwards, then --bind-policies. Generated
metadata is part of the reviewed native variant, never an ambient host fallback.
"""
import argparse
import base64
import json
from pathlib import Path
import re

UNITS = {
    'native-bootstrap': (('source-build/native-bootstrap',), ()),
    'native-build-support': (('source-build/native-build-support', 'verification/parser'), ('native-bootstrap',)),
    'libutil-header': (('products/include/libutil.h', 'source-build/libutil-header'), ('native-build-support',)),
    'expand-number': (('documentation/expand_number.3', 'products/lib/libdaemonarchy_expand_number_pie.a', 'source-build/expand-number'), ('libutil-header', 'native-build-support')),
    'truncate': (('documentation/truncate.1', 'products/bin/truncate', 'source-build/truncate'), ('expand-number', 'libutil-header', 'native-build-support')),
}


def package_requests(abi):
    if re.fullmatch(r'FreeBSD:16:(amd64|aarch64)', abi) is None:
        raise ValueError('select an explicit supported FreeBSD 16 native package ABI')
    return {name: dict(schema='literate-ai/retained-unit-package-request@1',
        unit_name=name, output_prefixes=sorted(prefixes), whole_payload=False,
        license_path='COPYRIGHT', package='daemonarchy-src-unit-'+name,
        version='1.0.0', origin='daemonarchy-src/'+name,
        prefix='/usr/local/share/daemonarchy-src/retained',
        dependencies=[dict(unit_name=dependency, kind='build-input',
            required_abi=abi, required_version='1.0.0') for dependency in sorted(dependencies)])
        for name, (prefixes, dependencies) in UNITS.items()}


def bind_policies(root, *, unit_acceptance=False):
    from literate_ai.adapters.component_lock_application import current_project_component_locks
    from literate_ai.contracts.retained_project_acceptance import RetainedProjectAcceptancePolicy
    from literate_ai.projects import LoadedProject, ProjectConfigurationStore
    snapshot = ProjectConfigurationStore.discover(root)
    project = LoadedProject(root, snapshot.definition)
    locks = sorted(lock.identity.uri for lock in current_project_component_locks(project))
    if len(locks) != len(UNITS):
        raise ValueError('the complete five-unit lock set is required')
    utility = root/'verification/retained-project-acceptance.json'
    original = json.loads(utility.read_bytes())
    if len(original['cases']) not in (11,171) or any(c['action'] != 'accept-truncate' for c in original['cases'][:11]):
        raise ValueError('the original eleven utility expectations must remain complete')
    previous_cases = original['cases']
    original['cases'] = previous_cases[:11]
    original['component_locks'] = locks
    combined = {**original, 'cases': list(original['cases'])}
    independent = json.loads((root/'verification/parser-consumers-20261204/cases.json').read_bytes())['cases']
    if len(independent) != 160:
        raise ValueError('the complete independent parser inventory is required')
    for index, case in enumerate(independent):
        if case['result'] == 0:
            expected = '0 0 '+str(case['value'])+'\n'
        else:
            # Bind the selected FreeBSD errno contract; error output values are unspecified.
            error = {'EINVAL': 22, 'ERANGE': 34}[case['errno']]
            expected = '-1 '+str(error)+'\n'
        combined['cases'].append(dict(action='accept-parser',
            argv=[case['input']], executable='verification/parser/'+case['consumer'],
            expected_exit=0, expected_stderr='',
            expected_stdout=base64.b64encode(expected.encode()).decode(),
            id='parser-'+case['consumer']+'-'+str(index).zfill(3),stdin='',timeout_seconds=10))
    if len(previous_cases) == 171 and previous_cases != combined['cases']:
        raise ValueError('existing combined expectations differ from the original utility/parser inventory')
    for path, value in [(utility, combined if unit_acceptance else original),
                        (root/'verification/retained-project-unit-acceptance.json', combined)]:
        RetainedProjectAcceptancePolicy.from_dict(value)
        path.write_text(json.dumps(value, sort_keys=True, separators=(',', ':'))+'\n')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--project', type=Path, default=Path.cwd())
    parser.add_argument('--abi', required=True)
    parser.add_argument('--bind-policies', action='store_true', help='require current locks and bind withheld expectations; do not rewrite declarations')
    parser.add_argument('--unit-acceptance', action='store_true',
                        help='with --bind-policies, explicitly select all 171 cases at the canonical withheld path')
    args = parser.parse_args()
    root = args.project.resolve(strict=True)
    requests = package_requests(args.abi)
    if args.unit_acceptance and not args.bind_policies:
        parser.error('--unit-acceptance requires --bind-policies')
    if args.bind_policies:
        for name, request in requests.items():
            actual = json.loads((root/'tools/daemonarchy/components'/name/'unit.package-unit.json').read_bytes())
            if actual != request:
                raise ValueError('unit declarations differ from the explicit ABI variant')
        bind_policies(root, unit_acceptance=args.unit_acceptance)
    else:
        for name, request in requests.items():
            (root/'tools/daemonarchy/components'/name/'unit.package-unit.json').write_text(json.dumps(request,indent=2)+'\n')
    print(json.dumps(dict(schema='daemonarchy/unit-package-preparation@1',abi=args.abi,
        units=sorted(requests),policies_bound=args.bind_policies,unit_acceptance=args.unit_acceptance,execution_authorized=False,
        SDK_admitted=False,package_qualified=False,release_authorized=False)))


if __name__ == '__main__':
    main()
