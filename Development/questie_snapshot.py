"""Deterministic byte-preserving snapshot emitter for both client compilers."""
from lua_compat import BACKENDS, CONSTANT_LIMIT, compiler, compile_source


def serialize_snapshot(keys, records, overrides, *, literal, batch_size=256, constant_limit=CONSTANT_LIMIT):
    if batch_size < 1 or constant_limit < 1:
        raise ValueError('Snapshot batch size and constant limit must be positive')
    engines = {name: compiler(name) for name in BACKENDS}

    def check(code, name):
        for backend, (vm, parse) in engines.items():
            compile_source(vm, parse, backend, name, code, constant_limit)

    def group(rows):
        code = b'do local function append(t)\n'+b'\n'.join(b't['+literal(k)+b']='+literal(v) for k, v in rows)+b'\nend append(records) end\n'
        try:
            check(code, 'QuestieSnapshot.batch')
        except ValueError as error:
            if len(rows) == 1:
                raise ValueError('Quest ID '+str(rows[0][0])+' cannot fit snapshot compiler limits: '+str(error)) from error
            middle = len(rows)//2
            return group(rows[:middle])+group(rows[middle:])
        return code

    def emit(values):
        rows = sorted(values.items())
        return b''.join(group(rows[i:i+batch_size]) for i in range(0, len(rows), batch_size))

    code = (b'-- Questie-335 9.9.4-335; generated with bounded Lua 5.1/LuaJIT functions.\n'
        b'local MCR=MortoizeCarboniteRevisited; if not MCR or MCR.blocked then return end\n'
        b'MCR.questieSnapshotReady=false\nlocal keys='+literal(keys)+b'\nlocal records={}\n')
    code += emit(records)
    code += b'if UnitFactionGroup("player")=="Horde" then\n'+emit(overrides)+b'end\n'
    code += b'MCR.QuestieKeys=keys\nMCR.QuestieRecords=records\nMCR.questieSnapshotReady=true\n'
    check(code, 'QuestieSnapshot.lua')
    return code
