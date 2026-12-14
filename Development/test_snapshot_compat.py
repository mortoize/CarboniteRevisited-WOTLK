"""Pinned complete database values and real startup entry points on both engines."""
from pathlib import Path
import hashlib
import importlib
import struct
import os
import zipfile
import unittest
import xml.etree.ElementTree as ET
from lua_compat import BACKENDS, validate_lua
from questie_snapshot import serialize_snapshot

ROOT = Path(__file__).resolve().parents[1]
ADDON = ROOT/'Source/ElvUI_CarboniteRevisited'
EXPECTED = {'Alliance': 'e19112cb77be6c9ed61e88d080e6231316187693f821815ef735dd9aa3e5f400',
            'Horde': '922b9f7ee450183e5a970b54059d4a6b0e4cfd41e067898d966f2a6b869864bb'}


def addon_bytes(relative):
    archive = os.environ.get('MCR_COMPAT_ARCHIVE')
    if archive:
        with zipfile.ZipFile(archive) as z: return z.read('ElvUI_CarboniteRevisited/'+relative)
    return (ADDON/relative).read_bytes()


def scalar(value):
    if isinstance(value, bool): return b'B1' if value else b'B0'
    if isinstance(value, (int, float)): return b'N'+struct.pack('>d', value)
    if isinstance(value, bytes): return b'S'+str(len(value)).encode()+b':'+value
    if value is None: return b'Z'
    raise TypeError(type(value))


def digest(value):
    result = hashlib.sha256()
    def emit(item):
        if hasattr(item, 'items'):
            rows = sorted((scalar(k), v) for k, v in item.items())
            result.update(b'T'+str(len(rows)).encode()+b'{')
            for key, child in rows: result.update(key); emit(child)
            result.update(b'}')
        else: result.update(scalar(item))
    emit(value)
    return result.hexdigest()


def runtime(backend, faction='Alliance'):
    vm = importlib.import_module('lupa.'+backend).LuaRuntime(encoding=None, unpack_returned_tuples=True)
    vm.globals().FACTION = faction.encode()
    vm.execute(b'MortoizeCarboniteRevisited={};function UnitFactionGroup()return FACTION end')
    return vm


class SnapshotCompatibilityTests(unittest.TestCase):
    def test_snapshot_matches_frozen_faction_digests(self):
        data = addon_bytes('Database/QuestieSnapshot.lua')
        for backend in BACKENDS:
            for faction, expected in EXPECTED.items():
                with self.subTest(backend=backend, faction=faction):
                    vm = runtime(backend, faction); vm.execute(data)
                    m = vm.globals().MortoizeCarboniteRevisited
                    self.assertEqual(expected, digest(m[b'QuestieRecords']))
                    self.assertEqual("826c78d0f2c296e55a78f305627b5b3b5144d7193109d8b1a901640084d0716b", digest(m[b'QuestieKeys']))
                    self.assertEqual(9090, len(list(m[b'QuestieRecords'].keys())))
                    self.assertTrue(m[b'questieSnapshotReady'])

    def test_snapshot_has_compiler_headroom(self):
        result = validate_lua({'QuestieSnapshot.lua': addon_bytes('Database/QuestieSnapshot.lua')})
        self.assertLessEqual(result['luajit21']['gc'], 32768)
        self.assertLessEqual(result['luajit21']['numeric'], 32768)
        self.assertGreater(result['luajit21']['prototypes'], 1)

    def test_failed_snapshot_never_publishes_partial_tables(self):
        data = addon_bytes('Database/QuestieSnapshot.lua')
        for backend in BACKENDS:
            with self.subTest(backend=backend):
                vm = runtime(backend)
                vm.execute(b'''oldKeys={sentinel=7};oldRecords={sentinel=11};
                  MortoizeCarboniteRevisited.QuestieKeys=oldKeys;MortoizeCarboniteRevisited.QuestieRecords=oldRecords;
                  function UnitFactionGroup()error('synthetic faction failure')end''')
                with self.assertRaisesRegex(Exception, 'synthetic faction failure'): vm.execute(data)
                self.assertTrue(vm.eval(b'MortoizeCarboniteRevisited.QuestieKeys==oldKeys'))
                self.assertTrue(vm.eval(b'MortoizeCarboniteRevisited.QuestieRecords==oldRecords'))
                self.assertFalse(vm.globals().MortoizeCarboniteRevisited[b'questieSnapshotReady'])

    def test_incomplete_snapshot_blocks_before_engine(self):
        tree = ET.fromstring(addon_bytes('Legacy/Frames.xml'))
        handlers = [e.text.encode() for e in tree.iter() if e.tag.rsplit('}', 1)[-1] in ('OnLoad', 'OnEvent', 'OnUpdate') and e.text and 'Nx:NXOn' in e.text]
        for backend in BACKENDS:
            for case in ('absent', 'partial', 'missing-key', 'empty', 'wrong-keys-type', 'wrong-records-type'):
                with self.subTest(backend=backend, case=case):
                    vm = runtime(backend)
                    vm.execute(b'''ElvUI={{}};SlashCmdList={};messages={};frames={};
                      function IsAddOnLoaded()return false end
                      DEFAULT_CHAT_FRAME={AddMessage=function(_,m)messages[#messages+1]=m end};
                      function CreateFrame()local f={};frames[#frames+1]=f;
                       function f:RegisterEvent()end;function f:SetScript(k,v)self[k]=v end;return f end''')
                    vm.execute(b'local f=assert(loadstring(...));f("ElvUI_CarboniteRevisited",{})', addon_bytes('Bootstrap.lua'))
                    if case != 'absent':
                        vm.execute(addon_bytes('Database/QuestieSnapshot.lua'))
                        if case == 'partial': vm.execute(b'MortoizeCarboniteRevisited.questieSnapshotReady=false')
                        if case == 'missing-key': vm.execute(b'MortoizeCarboniteRevisited.QuestieKeys.name=nil')
                        if case == 'empty': vm.execute(b'MortoizeCarboniteRevisited.QuestieRecords={}')
                        if case == 'wrong-keys-type': vm.execute(b'MortoizeCarboniteRevisited.QuestieKeys="invalid"')
                        if case == 'wrong-records-type': vm.execute(b'MortoizeCarboniteRevisited.QuestieRecords="invalid"')
                    vm.execute(addon_bytes('Database/Provider.lua'))
                    m = vm.globals().MortoizeCarboniteRevisited
                    self.assertTrue(m[b'blocked']); self.assertFalse(m[b'ready'])
                    self.assertIsNone(m[b'Database']); self.assertIsNotNone(m[b'initializationError'])
                    vm.execute(b'Nx=setmetatable({},{__index=function()error("engine accessed after failed snapshot")end})')
                    for _ in range(3):
                        for handler in handlers: vm.execute(handler)
                        vm.execute(b'frames[1].OnEvent(frames[1],"PLAYER_LOGIN")')
                    self.assertEqual(1, len(list(vm.globals().messages.values())))
                    self.assertIn(b'Quest database', vm.globals().messages[1])

    def test_complete_snapshot_prepares_on_both_backends(self):
        from database_fixture import setup
        for backend in BACKENDS:
            with self.subTest(backend=backend):
                vm = setup(backend=backend, archive=os.environ.get("MCR_COMPAT_ARCHIVE"))
                self.assertEqual(9090, vm.eval(b'function()local n=0;for _ in pairs(db.native)do n=n+1 end;return n end')())
                self.assertIsNotNone(vm.globals().db[b'native'][783])

    def test_engine_string_values_preserved(self):
        data = addon_bytes('Legacy/Engine.lua')
        validate_lua({'Engine.lua': data})
        map_line = next(line for line in data.split(b'\n') if line.startswith(b'Map.InI1='))
        backdrop = next(line for line in data.split(b'\n') if line.startswith(b'local bd=') and b'UI-SliderBar-Background' in line)
        for backend in BACKENDS:
            vm = runtime(backend)
            maps = vm.execute(b'local Map={};'+map_line+b'\nreturn Map.InI1')
            self.assertEqual(b'HallsofReflectionHallsofReflection1_', maps[14156][3])
            bd = vm.execute(backdrop+b'\nreturn bd')
            self.assertEqual(b'InterfaceButtonsUI-SliderBar-Background', bd[b'bgFile'])
            self.assertEqual(b'InterfaceButtonsUI-SliderBar-Border', bd[b'edgeFile'])

    def test_initialization_failure_retains_first_reason_and_clears_pending_actions(self):
        for backend in BACKENDS:
            with self.subTest(backend=backend):
                vm = runtime(backend)
                vm.execute(b'''ElvUI={{}};SlashCmdList={};messages={};function IsAddOnLoaded()return false end
                  DEFAULT_CHAT_FRAME={AddMessage=function(_,m)messages[#messages+1]=m end};
                  function CreateFrame()return {RegisterEvent=function()end,SetScript=function()end}end''')
                vm.execute(b'assert(loadstring(...))("ElvUI_CarboniteRevisited",{})', addon_bytes('Bootstrap.lua'))
                vm.execute(b'''local m=MortoizeCarboniteRevisited;m.ready=true;m.pendingOptions=true;
                  m.pendingOptionsPage='quest';m.pendingHelp=true;m.pendingHelpTopic='help';
                  m:FailInitialization('first reason');m:FailInitialization('second reason');
                  m:ReportInitializationError();m:ReportInitializationError()''')
                m = vm.globals().MortoizeCarboniteRevisited
                self.assertEqual(b'first reason', m[b'initializationError'])
                self.assertFalse(m[b'ready']);self.assertTrue(m[b'blocked'])
                for field in (b'pendingOptions', b'pendingOptionsPage', b'pendingHelp', b'pendingHelpTopic'):
                    self.assertIsNone(m[field])
                self.assertEqual(1, len(list(vm.globals().messages.values())))
                self.assertEqual(b'|cff1784d1MCR:|r first reason', vm.globals().messages[1])


class SnapshotSerializerTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        path = ROOT/'Source/Developer/build_database.py'
        spec = importlib.util.spec_from_file_location('snapshot_builder', path)
        cls.builder = importlib.util.module_from_spec(spec); spec.loader.exec_module(cls.builder)

    def emit(self, records, overrides=None, **options):
        return serialize_snapshot({b'name': 1}, records, overrides or {}, literal=self.builder.lua_literal, **options)

    def test_serializer_empty_and_batch_boundaries(self):
        for count, prototypes in [(0, 1), (1, 2), (255, 2), (256, 2), (257, 3)]:
            with self.subTest(case=count):
                data = self.emit({i: {b'value': i} for i in range(1, count+1)})
                self.assertEqual(prototypes, validate_lua({'snapshot.lua': data})['luajit21']['prototypes'])
                for backend in BACKENDS:
                    vm = runtime(backend); vm.execute(data)
                    actual = self.builder.lua_python(vm.globals().MortoizeCarboniteRevisited[b'QuestieRecords'])
                    self.assertEqual({i: {b'value': i} for i in range(1, count+1)}, actual)

    def test_serializer_is_deterministic_and_preserves_binary_faction_overrides(self):
        binary = b'\x00\xff\n"\\\r'
        a = {2: {b'value': False}, 1: {b'value': binary}}
        overrides = {1: {b'value': b'Horde'}, 3: {b'value': binary}}
        data = self.emit(a, overrides)
        self.assertEqual(data, self.emit(dict(reversed(list(a.items()))), dict(reversed(list(overrides.items())))))
        for backend in BACKENDS:
            for faction in ('Alliance', 'Horde'):
                with self.subTest(backend=backend, faction=faction):
                    vm = runtime(backend, faction); vm.execute(data)
                    actual = self.builder.lua_python(vm.globals().MortoizeCarboniteRevisited[b'QuestieRecords'])
                    self.assertEqual({**a, **(overrides if faction == 'Horde' else {})}, actual)

    def test_serializer_splits_group_that_exceeds_constant_budget(self):
        rows = {i: {b'value': str(i).encode()} for i in range(1, 258)}
        data = self.emit(rows, batch_size=257, constant_limit=128)
        result = validate_lua({'snapshot.lua': data}, constant_limit=128)['luajit21']
        self.assertGreater(result['prototypes'], 2)
        for backend in BACKENDS:
            vm = runtime(backend); vm.execute(data)
            self.assertEqual(rows, self.builder.lua_python(vm.globals().MortoizeCarboniteRevisited[b'QuestieRecords']))

    def test_serializer_reports_single_oversized_quest_without_truncating(self):
        with self.assertRaisesRegex(ValueError, 'Quest ID 783 cannot fit'):
            self.emit({783: {i: {b'value': str(i).encode()} for i in range(100)}}, constant_limit=16)

    def test_serializer_rejects_nonpositive_limits(self):
        for index, options in enumerate(({'batch_size': 0}, {'batch_size': -1}, {'constant_limit': 0}, {'constant_limit': -1})):
            with self.subTest(case=index):
                with self.assertRaisesRegex(ValueError, 'must be positive'): self.emit({}, **options)


if __name__ == '__main__': unittest.main()
