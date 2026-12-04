"""Preserve selected ABI edges, withheld cases and source/build namespace custody."""
import base64
from dataclasses import replace
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import tempfile
from types import SimpleNamespace
import unittest

BASE=Path(__file__).resolve().parent
ROOT=BASE.parents[1]

def load(name, filename):
    spec=importlib.util.spec_from_file_location(name,BASE/filename)
    module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module);return module

intent=load('unit_intent','prepare-unit-packages.py')
payload=load('unit_payload','package-source-stage.py')


class UnitIntentTests(unittest.TestCase):
    def test_explicit_topology_capability_reaches_the_actual_export_reader(self):
        from literate_ai.adapters.retained_project_execution import RetainedProjectExecutionWorkspace
        from literate_ai.contracts.retained_project import RetainedProjectLimits
        creator=load('topology_unit_profile','prepare-retained-profile.py')
        with tempfile.TemporaryDirectory() as directory:
            root=Path(directory);(root/'input').write_bytes(b'fixture source')
            (root/'input').chmod(0o644)
            outputs=root/'outputs';payload=outputs/'payload';payload.mkdir(parents=True)
            original=payload/'file';original.write_bytes(b'closed source payload');original.chmod(0o644)
            (payload/'alias').symlink_to('file');os.link(original,payload/'physical-alias')
            for selected in (False,True):
                manifest=creator.discover_selected_inputs(root,{'input':'source'},
                    RetainedProjectLimits(16,1024,4096),unit_packages=selected)
                execution=SimpleNamespace(outputs=outputs,manifest=manifest,_output_executable_paths=lambda _:())
                discover=lambda:RetainedProjectExecutionWorkspace._discover_output_manifest(
                    execution,('payload',),{'payload':'retained-output'})
                if not selected:
                    self.assertIsNone(manifest.tree_policy)
                    with self.assertRaisesRegex(ValueError,'redirected'):
                        discover()
                    continue
                self.assertIsNotNone(manifest.tree_policy)
                self.assertFalse(manifest.tree_policy.case_sensitive)
                observed=discover();members={m.path:m for m in observed.members}
                self.assertEqual(members['payload/alias'].symlink_target,'file')
                self.assertEqual(members['payload/physical-alias'].hardlink_target,'payload/file')
                (payload/'escape').symlink_to('../../input')
                with self.assertRaises(ValueError):
                    discover()

    def test_unit_profile_uses_the_actual_canonical_withheld_policy_reader(self):
        from literate_ai.adapters.retained_project_acceptance import read_retained_acceptance_policy
        from literate_ai.adapters.retained_project_inputs import discover_retained_project_inputs
        from literate_ai.contracts import ContentIdentity
        from literate_ai.contracts.retained_project import RetainedProjectLimits
        from literate_ai.contracts.retained_project_lifecycle import RetainedProjectProfile
        creator=load('canonical_unit_profile','prepare-retained-profile.py')
        inventory=json.loads((BASE/'retained/original-cases.json').read_bytes())
        with tempfile.TemporaryDirectory() as directory:
            root=Path(directory);(root/'verification').mkdir()
            canonical=root/'verification/retained-project-acceptance.json'
            canonical.write_bytes((ROOT/'verification/retained-project-acceptance.json').read_bytes())
            with self.assertRaisesRegex(ValueError,'--unit-acceptance'):
                creator.acceptance_document(root,True)
            canonical.write_bytes((ROOT/'verification/retained-project-unit-acceptance.json').read_bytes())
            canonical.chmod(0o644)
            path,policy=creator.acceptance_document(root,True)
            self.assertEqual(path,canonical)
            self.assertEqual(len(policy.cases),171)
            with self.assertRaises(ValueError):
                creator.acceptance_document(root,False)
            actions=creator.lifecycle_actions('aarch64',None,inventory,policy,True,'generated/ownership.json')
            identity=ContentIdentity.parse_uri('sha256:'+'0'*64)
            digest=ContentIdentity.parse_uri('sha256:'+hashlib.sha256(canonical.read_bytes()).hexdigest())
            profile=RetainedProjectProfile('freebsd',identity,identity,identity,identity,identity,
                (('python','fixture/python',identity),),actions,('products','verification/parser'),digest)
            (root/'input').write_bytes(b'fixture input; withheld expectations stay outside inputs')
            (root/'input').chmod(0o644)
            manifest=discover_retained_project_inputs(root,{'input':'source'},RetainedProjectLimits(2,1024,1024))
            observed=read_retained_acceptance_policy(root,profile,policy.component_locks,manifest)
            self.assertEqual(observed,policy)
            canonical.write_bytes((ROOT/'verification/retained-project-acceptance.json').read_bytes())
            with self.assertRaisesRegex(ValueError,'document-changed'):
                read_retained_acceptance_policy(root,profile,policy.component_locks,manifest)

    def test_complete_build_precedes_original_tests_docs_and_acceptance(self):
        from literate_ai.contracts import ContentIdentity
        from literate_ai.contracts.retained_project_acceptance import RetainedProjectAcceptancePolicy
        from literate_ai.contracts.retained_project_lifecycle import RetainedProjectProfile
        creator=load('unit_profile','prepare-retained-profile.py')
        inventory=json.loads((BASE/'retained/original-cases.json').read_bytes())
        identity=ContentIdentity.parse_uri('sha256:'+'0'*64)
        for unit_packages in (False,True):
            name='retained-project-unit-acceptance.json' if unit_packages else 'retained-project-acceptance.json'
            policy=RetainedProjectAcceptancePolicy.from_dict(json.loads((ROOT/'verification'/name).read_bytes()))
            actions=creator.lifecycle_actions('aarch64',None,inventory,policy,unit_packages,'generated/source-ownership.json')
            profile=RetainedProjectProfile('freebsd',identity,identity,identity,identity,identity,
                (('python','fixture/python',identity),),actions,('products',),identity)
            self.assertEqual(len(profile.actions),6 if unit_packages else 4)
            by_id={a.action_id:a for a in actions}
            self.assertEqual(len(by_id['original-tests'].inventory),24)
            self.assertEqual(len(by_id['accept-truncate'].inventory),11)
            self.assertTrue(all(a.timeout_seconds==300 for a in actions))
            if unit_packages:
                self.assertEqual(len(by_id['accept-parser'].inventory),160)
                self.assertLess(list(by_id).index('stage-package-inputs'),list(by_id).index('original-tests'))
                # Reproduce the native refusal: these stages omit the added build.
                incomplete=tuple(replace(a,requires=('build-original',))
                    if a.stage in ('test','docs') else a for a in actions)
                with self.assertRaisesRegex(ValueError,'complete declared build'):
                    replace(profile,actions=incomplete)

    def test_both_native_variants_bind_exact_typed_abi_and_version_edges(self):
        from literate_ai.contracts.retained_unit_requests import RetainedUnitPackageRequest
        for abi in ('FreeBSD:16:amd64','FreeBSD:16:aarch64'):
            with self.subTest(abi=abi):
                requests={name:RetainedUnitPackageRequest.from_dict(row) for name,row in intent.package_requests(abi).items()}
                self.assertEqual(set(requests),payload.UNITS)
                for request in requests.values():
                    self.assertFalse(request.whole_payload)
                    self.assertTrue(request.output_prefixes)
                    for edge in request.dependencies:
                        self.assertEqual(edge.required_abi,abi)
                        self.assertEqual(edge.required_version,requests[edge.unit_name].version)
                        self.assertEqual(edge.kind,'build-input')
        for abi in ('host','native','FreeBSD:16:arm64','FreeBSD:15:amd64','Linux:16:aarch64'):
            with self.subTest(abi=abi),self.assertRaises(ValueError):
                intent.package_requests(abi)

    def test_original_utility_expectations_and_original_case_inventory_are_unchanged(self):
        policy=json.loads((ROOT/'verification/retained-project-acceptance.json').read_bytes())
        body=json.dumps(policy['cases'],sort_keys=True,separators=(',',':')).encode()
        self.assertEqual(hashlib.sha256(body).hexdigest(),'bf8dbc8df36c6e6ef82ef68bf00b0d4199172096313ba6fd7d3d0cda29207888')
        self.assertEqual(hashlib.sha256((BASE/'retained/original-cases.json').read_bytes()).hexdigest(),'f27b4e827b42b0d553a8603ad2842a0dd8e95f0f2448890e2eaa89d322f5146e')

    def test_combined_policy_withholds_all_parser_expectations_and_avoids_unspecified_error_values(self):
        from literate_ai.contracts.retained_project_acceptance import RetainedProjectAcceptancePolicy
        utility=json.loads((ROOT/'verification/retained-project-acceptance.json').read_bytes())
        combined=json.loads((ROOT/'verification/retained-project-unit-acceptance.json').read_bytes())
        RetainedProjectAcceptancePolicy.from_dict(combined)
        self.assertEqual(combined['cases'][:11],utility['cases'])
        self.assertEqual(combined['component_locks'],utility['component_locks'])
        cases=combined['cases'][11:]
        self.assertEqual(len(cases),160)
        self.assertEqual({c['action'] for c in cases},{'accept-parser'})
        self.assertEqual({c['executable'].rsplit('/',1)[1] for c in cases},{'signed-direct','signed-generic','unsigned-direct','unsigned-generic'})
        errors=[c for c in cases if base64.b64decode(c['expected_stdout']).startswith(b'-1 ')]
        self.assertEqual(len(errors),84)
        self.assertTrue(all(len(base64.b64decode(c['expected_stdout']).split())==2 for c in errors))
        self.assertNotIn(b'expected_stdout',(BASE/'retained/parser-consumer.c').read_bytes())


class SourceBuildCustodyTests(unittest.TestCase):
    def fixture(self, root):
        inputs,outputs=root/'inputs',root/'outputs';inputs.mkdir(mode=0o700);outputs.mkdir(mode=0o700)
        for name in payload.UNITS:
            folder=inputs/name;folder.mkdir();f=folder/'file';f.write_bytes(name.encode());f.chmod(0o644)
        return inputs,outputs,{name:name for name in payload.UNITS}

    def test_preserve_symlink_text_hardlink_groups_bytes_and_private_backing_roots(self):
        with tempfile.TemporaryDirectory() as directory:
            inputs,outputs,ownership=self.fixture(Path(directory))
            original=inputs/'native-bootstrap/file';original.chmod(0o755)
            (inputs/'native-bootstrap/alias').symlink_to('file')
            os.link(original,inputs/'native-bootstrap/physical-alias')
            old=os.umask(0o077)
            try:count=payload.stage_sources(inputs,outputs,ownership)
            finally:os.umask(old)
            self.assertEqual(count,7)
            tree=outputs/'source-build/native-bootstrap/native-bootstrap'
            self.assertEqual(os.readlink(tree/'alias'),'file')
            self.assertEqual((tree/'alias').read_bytes(),b'native-bootstrap')
            self.assertEqual((tree/'file').stat().st_ino,(tree/'physical-alias').stat().st_ino)
            self.assertEqual((tree/'file').stat().st_mode&0o777,0o755)
            self.assertEqual(inputs.stat().st_mode&0o777,0o700)
            self.assertEqual(outputs.stat().st_mode&0o777,0o700)
            self.assertEqual(tree.stat().st_mode&0o777,0o755)

    def test_readonly_snapshot_restores_logical_output_modes_without_changing_inputs(self):
        with tempfile.TemporaryDirectory() as directory:
            inputs,outputs,ownership=self.fixture(Path(directory))
            executable=inputs/'native-bootstrap/file';executable.chmod(0o555)
            (executable.parent/'alias').symlink_to('file')
            os.link(executable,executable.parent/'physical-alias')
            for name in payload.UNITS-{'native-bootstrap'}:
                (inputs/name/'file').chmod(0o444)
            before={str(f.relative_to(inputs)):(f.lstat().st_mode,f.read_bytes())
                    for f in inputs.rglob('*') if f.is_file()}
            payload.stage_sources(inputs,outputs,ownership)
            for name in payload.UNITS:
                destination=outputs/'source-build'/name/name/'file'
                self.assertEqual(destination.stat().st_mode&0o777,0o755 if name=='native-bootstrap' else 0o644)
            tree=outputs/'source-build/native-bootstrap/native-bootstrap'
            self.assertEqual(os.readlink(tree/'alias'),'file')
            self.assertEqual((tree/'file').stat().st_ino,(tree/'physical-alias').stat().st_ino)
            self.assertEqual({str(f.relative_to(inputs)):(f.lstat().st_mode,f.read_bytes())
                for f in inputs.rglob('*') if f.is_file()},before)
            self.assertEqual(inputs.stat().st_mode&0o777,0o700)

    def test_private_or_shared_writable_input_modes_refuse_before_export(self):
        for mode in (0o400,0o600,0o777):
            with self.subTest(mode=oct(mode)),tempfile.TemporaryDirectory() as directory:
                inputs,outputs,ownership=self.fixture(Path(directory))
                (inputs/'native-bootstrap/file').chmod(mode)
                with self.assertRaises(ValueError):
                    payload.stage_sources(inputs,outputs,ownership)
                self.assertFalse((outputs/'source-build').exists())

    def test_foreign_or_escaping_links_and_unowned_inputs_refuse_before_export(self):
        for operation in ('cross-unit','absolute','unowned','cross-hardlink'):
            with self.subTest(operation=operation),tempfile.TemporaryDirectory() as directory:
                inputs,outputs,ownership=self.fixture(Path(directory))
                path=inputs/'native-bootstrap/alias'
                if operation=='cross-unit':path.symlink_to('../libutil-header/file')
                elif operation=='absolute':path.symlink_to(str(inputs/'native-bootstrap/file'))
                elif operation=='cross-hardlink':os.link(inputs/'libutil-header/file',path)
                else:(inputs/'unowned').write_text('unexpected input')
                with self.assertRaises(ValueError):payload.stage_sources(inputs,outputs,ownership)
                self.assertFalse((outputs/'source-build').exists())

    def test_noncanonical_or_missing_ownership_refuses_before_export(self):
        for prefix in ('.','../escape','/absolute','native-bootstrap//file','missing'):
            with self.subTest(prefix=prefix),tempfile.TemporaryDirectory() as directory:
                inputs,outputs,ownership=self.fixture(Path(directory));ownership[prefix]='native-bootstrap'
                with self.assertRaises(ValueError):payload.stage_sources(inputs,outputs,ownership)
                self.assertFalse((outputs/'source-build').exists())


if __name__=='__main__':
    unittest.main()
