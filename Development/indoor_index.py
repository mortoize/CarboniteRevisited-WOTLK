"""Deterministic metadata-only index from the pinned, byte-preserved geometry."""
from pathlib import Path
import argparse,json,re
from lupa.lua51 import LuaRuntime

ROOT=Path(__file__).resolve().parents[1]/'Source'
OUTPUT=ROOT/'ElvUI_CarboniteRevisited/Database/IndoorIndex.lua'
def compile_index():
    l=LuaRuntime(encoding=None,unpack_returned_tuples=True)
    l.execute(b'MortoizeCarboniteRevisited={}')
    l.execute((ROOT/'MCR_IndoorData/IndoorPaths.lua').read_bytes())
    records=l.globals().MortoizeCarboniteRevisited.IndoorRecords
    lines=['-- Pinned IndoorPaths metadata only. Geometry is loaded on first matching destination.',
           'local M=MortoizeCarboniteRevisited','M.IndoorIndex={']
    for i in range(1,len(records)+1):
        row={key.decode():value.decode()if isinstance(value,bytes)else value for key,value in records[i].items()if key!=b'data'}
        assert all(re.fullmatch('[A-Za-z][A-Za-z0-9_]*',key)for key in row)
        def quote(value):return json.dumps(value,ensure_ascii=False)if isinstance(value,str)else str(value)
        lines.append('{'+','.join(key+'='+quote(value)for key,value in sorted(row.items()))+'},')
    return '\n'.join(lines+['}'])+'\n'
def main():
    parser=argparse.ArgumentParser();parser.add_argument('--check',action='store_true');args=parser.parse_args()
    text=compile_index()
    if args.check:assert OUTPUT.read_text('utf-8')==text,'Stale IndoorPaths metadata'
    else:OUTPUT.write_text(text,'utf-8',newline='\n')
    print('Indoor metadata index is current')
if __name__=='__main__':main()
