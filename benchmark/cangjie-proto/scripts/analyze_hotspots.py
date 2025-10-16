#!/usr/bin/env python3
import argparse
import gzip
import io
import json
import os
import re
import sys
from collections import Counter, defaultdict
from typing import Any, Dict, List, Optional, Tuple

def load_json_any(path: str) -> Any:
    if path.endswith('.gz'):
        with gzip.open(path, 'rt', encoding='utf-8') as f:
            return json.load(f)
    with open(path, 'r', encoding='utf-8') as f:
        return json.load(f)

def norm_debug_id(s: str) -> str:
    return s.replace('-', '').upper()

def build_syms_index(syms: Dict[str, Any]) -> Dict[str, Dict[str, Any]]:
    idx: Dict[str, Dict[str, Any]] = {}
    strings = syms.get('string_table') or []
    for entry in syms.get('data', []):
        did = entry.get('debug_id')
        cid = entry.get('code_id')
        table = entry.get('symbol_table') or []
        arr: List[Tuple[int, int, str]] = []
        for rec in table:
            rva = int(rec.get('rva') or 0)
            size = int(rec.get('size') or 0)
            sym_idx = rec.get('symbol')
            if isinstance(sym_idx, int) and 0 <= sym_idx < len(strings):
                name = strings[sym_idx]
            else:
                name = 'UNKNOWN'
            arr.append((rva, rva + max(size, 1), name))
        arr.sort(key=lambda x: x[0])
        entry_obj = {'symbols': arr}
        if isinstance(did, str):
            idx[norm_debug_id(did)] = entry_obj
        if isinstance(cid, str):
            idx[cid.upper()] = entry_obj
    return idx

def lookup_symbol(symbols: List[Tuple[int, int, str]], addr: int) -> Optional[str]:
    lo, hi = 0, len(symbols)
    while lo < hi:
        mid = (lo + hi) // 2
        start, end, _ = symbols[mid]
        if addr < start:
            hi = mid
        else:
            lo = mid + 1
    i = lo - 1
    if 0 <= i < len(symbols):
        start, end, name = symbols[i]
        if start <= addr < end:
            return name
    return None

def is_hex_like(s: str) -> bool:
    return bool(re.fullmatch(r"0x[0-9a-fA-F]+", s))

def analyze_profile(profile_path: str, syms_path: Optional[str], limit: int) -> Tuple[List[Tuple[str, int, float]], Dict[str, int]]:
    prof = load_json_any(profile_path)
    threads = prof.get('threads') or []
    if not threads:
        return [], {}
    t = threads[0]

    string_arr = t.get('stringArray') or []
    libs = prof.get('libs') or []
    resource_table = t.get('resourceTable') or {}
    resource_lib = resource_table.get('lib') or []
    resource_name_idx = resource_table.get('name') or []

    stack_table = t.get('stackTable') or {}
    st_frame = stack_table.get('frame') or []

    frame_table = t.get('frameTable') or {}
    ft_func = frame_table.get('func') or []
    ft_addr = frame_table.get('address') or []

    func_table = t.get('funcTable') or {}
    func_name_idx = func_table.get('name') or []
    func_res_idx = func_table.get('resource') or []

    samples = t.get('samples') or {}
    stacks = samples.get('stack') or []

    syms_idx: Dict[str, Dict[str, Any]] = {}
    if syms_path and os.path.exists(syms_path):
        try:
            syms = load_json_any(syms_path)
            syms_idx = build_syms_index(syms)
        except Exception:
            syms_idx = {}

    lib_names: List[str] = []
    lib_breakpad: List[str] = []
    lib_codeid: List[str] = []
    for lib in libs:
        lib_names.append(str(lib.get('debugName') or lib.get('name') or 'unknown'))
        lib_breakpad.append(str(lib.get('breakpadId') or ''))
        lib_codeid.append(str(lib.get('codeId') or ''))

    counts: Counter = Counter()
    total_samples = 0

    cache_func_name: Dict[int, str] = {}

    for sidx in stacks:
        if sidx is None:
            continue
        if not isinstance(sidx, int):
            continue
        if sidx < 0 or sidx >= len(st_frame):
            continue
        frame_idx = st_frame[sidx]
        if frame_idx is None or not isinstance(frame_idx, int):
            continue
        if frame_idx < 0 or frame_idx >= len(ft_func):
            continue
        func_idx = ft_func[frame_idx]
        if func_idx is None or not isinstance(func_idx, int):
            continue

        if func_idx in cache_func_name:
            name = cache_func_name[func_idx]
        else:
            res_idx = func_res_idx[func_idx] if func_idx < len(func_res_idx) else None
            lib_idx = resource_lib[res_idx] if isinstance(res_idx, int) and res_idx < len(resource_lib) else None
            addr = ft_addr[frame_idx] if frame_idx < len(ft_addr) else None

            lib_label = 'unknown'
            resolved = None

            if isinstance(lib_idx, int) and 0 <= lib_idx < len(lib_names):
                lib_label = lib_names[lib_idx]
                bp = lib_breakpad[lib_idx]
                cid = lib_codeid[lib_idx]
                if syms_idx:
                    syms_entry = None
                    if cid:
                        syms_entry = syms_idx.get(cid.upper())
                    if not syms_entry and bp:
                        syms_entry = syms_idx.get(bp)
                    if syms_entry and isinstance(addr, int):
                        resolved = lookup_symbol(syms_entry['symbols'], addr)

            if not resolved:
                nidx = func_name_idx[func_idx] if func_idx < len(func_name_idx) else None
                if isinstance(nidx, int) and 0 <= nidx < len(string_arr):
                    s = str(string_arr[nidx])
                    if not is_hex_like(s):
                        resolved = s

            if not resolved:
                if isinstance(addr, int):
                    resolved = f"0x{addr:x}"
                else:
                    resolved = f"func_{func_idx}"

            name = f"{resolved} [{lib_label}]"
            cache_func_name[func_idx] = name

        counts[name] += 1
        total_samples += 1

    tops = counts.most_common(limit)
    result = [(name, cnt, (cnt / total_samples * 100.0) if total_samples else 0.0) for name, cnt in tops]
    return result, counts

def main() -> None:
    ap = argparse.ArgumentParser(description='Analyze Samply reports for hot spots (self samples by leaf frames).')
    ap.add_argument('reports', nargs='*', help='Paths to profile .json.gz files (defaults to reports/*.json.gz)')
    ap.add_argument('--reports-dir', default='reports', help='Directory with reports if files not specified')
    ap.add_argument('-n', '--limit', type=int, default=20, help='Top-N entries')
    ap.add_argument('--write-top', action='store_true', help='Write per-file top to .top.txt alongside profiles')
    ap.add_argument('--aggregate', action='store_true', help='Also output aggregate top across all inputs')
    ap.add_argument('--color', choices=['auto', 'always', 'never'], default='auto', help='Colorize output')
    ap.add_argument('--hot-pct', type=float, default=5.0, help='Hot threshold in percent for red color')
    ap.add_argument('--cold-pct', type=float, default=1.0, help='Cold threshold in percent for gray color')
    ap.add_argument('--lib-include', default='', help='Comma-separated substrings of library names to include')
    ap.add_argument('--lib-exclude', default='', help='Comma-separated substrings of library names to exclude')
    ap.add_argument('--summary-libs', action='store_true', help='Print per-library summary (counts and percentages)')
    args = ap.parse_args()

    inputs: List[str] = []
    if args.reports:
        inputs = args.reports
    else:
        base = args.reports_dir
        for fn in sorted(os.listdir(base)):
            if fn.endswith('.json.gz') and not fn.endswith('.syms.json.gz'):
                inputs.append(os.path.join(base, fn))

    if not inputs:
        print('No input profiles found.', file=sys.stderr)
        sys.exit(1)

    agg: Counter = Counter()
    agg_libs: Counter = Counter()
    use_color = (
        True if args.color == 'always' else False if args.color == 'never' else sys.stdout.isatty()
    )
    RED = '\x1b[31m'
    GRAY = '\x1b[90m'
    BOLD = '\x1b[1m'
    RESET = '\x1b[0m'

    include_lib = [s.strip().lower() for s in args.lib_include.split(',') if s.strip()]
    exclude_lib = [s.strip().lower() for s in args.lib_exclude.split(',') if s.strip()]

    def lib_allowed(lib_label: str) -> bool:
        ll = lib_label.lower()
        if include_lib and not any(p in ll for p in include_lib):
            return False
        if exclude_lib and any(p in ll for p in exclude_lib):
            return False
        return True

    for path in inputs:
        syms_path = None
        if path.endswith('.json.gz'):
            syms_candidate = path[:-len('.json.gz')] + '.json.syms.json'
            if os.path.exists(syms_candidate):
                syms_path = syms_candidate

        tops, counts = analyze_profile(path, syms_path, args.limit)

        print(f"\n=== {os.path.basename(path)} ===")
        lines_out: List[str] = []
        file_libs = Counter()
        for name, cnt, pct in tops:
            # Extract lib label from trailing [lib]
            lib_label = 'unknown'
            if name.endswith(']') and '[' in name:
                lib_label = name[name.rfind('[')+1:-1]
            if not lib_allowed(lib_label):
                continue
            line = f"{pct:6.2f}%\t{cnt:6d}\t{name}"
            lines_out.append(line)
            if use_color:
                styles: List[str] = []
                if pct >= args.hot_pct:
                    styles.append('31')  # red
                elif pct <= args.cold_pct:
                    styles.append('90')  # gray
                if 'libthrift_benchmark_cangjie_proto' in name:
                    styles.insert(0, '1')  # bold
                if styles:
                    print(f"\x1b[{';'.join(styles)}m{line}{RESET}")
                else:
                    print(line)
            else:
                print(line)

        if args.write_top:
            outp = path[:-len('.json.gz')] + '.top.txt' if path.endswith('.json.gz') else path + '.top.txt'
            with open(outp, 'w', encoding='utf-8') as f:
                for line in lines_out:
                    f.write(line + "\n")

        # Update per-lib aggregation from full counts (unfiltered)
        for n, c in counts.items():
            if n.endswith(']') and '[' in n:
                lib = n[n.rfind('[')+1:-1]
            else:
                lib = 'unknown'
            file_libs[lib] += c
            if lib_allowed(lib):
                agg[n] += c
                agg_libs[lib] += c

        if args.summary_libs and file_libs:
            total = sum(file_libs.values()) or 1
            print("-- libs summary --")
            for lib, c in file_libs.most_common():
                pct = c * 100.0 / total
                print(f"{pct:6.2f}%\t{c:6d}\t{lib}")

    if args.aggregate:
        total = sum(agg.values())
        print(f"\n=== AGGREGATE (all inputs) ===")
        for name, cnt in agg.most_common(args.limit):
            pct = (cnt / total * 100.0) if total else 0.0
            line = f"{pct:6.2f}%\t{cnt:6d}\t{name}"
            if use_color:
                styles: List[str] = []
                if pct >= args.hot_pct:
                    styles.append('31')
                elif pct <= args.cold_pct:
                    styles.append('90')
                if 'libthrift_benchmark_cangjie_proto' in name:
                    styles.insert(0, '1')
                if styles:
                    print(f"\x1b[{';'.join(styles)}m{line}{RESET}")
                else:
                    print(line)
            else:
                print(line)

        if args.summary_libs and agg_libs:
            total_lib = sum(agg_libs.values()) or 1
            print("\n-- libs summary (aggregate, filtered) --")
            for lib, c in agg_libs.most_common():
                pct = c * 100.0 / total_lib
                print(f"{pct:6.2f}%\t{c:6d}\t{lib}")

if __name__ == '__main__':
    main()
