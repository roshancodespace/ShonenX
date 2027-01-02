#!/usr/bin/env python3
"""Advisory locale-parity check for ShonenX i18n catalogs.

Compares every non-English catalog in lib/i18n against en.i18n.json and
reports, per namespace, which keys are missing (or have the wrong type).
The check is NON-BLOCKING: it always exits 0 so it can run in CI as a
warning-level step. It prints a compact per-namespace gap report plus a
full missing-key list.

Usage:
    python3 scripts/check_locale_parity.py
    python3 scripts/check_locale_parity.py --verbose

Pluralization note: slang only generates accessor methods for plural
sub-keys that its own plural logic considers valid. Japanese (ja) and
Cantonese (yue) use only the zero/other plural rules, so `one` sub-keys
present in English but absent in those catalogs are expected and are
treated as optional (skipped) for those locales.
"""

import json
import re
import sys
from pathlib import Path

# Locales whose plural rules do not include "one", so `*.one` sub-keys
# in the English catalog are optional there.
OPTIONAL_PLURAL_SUBKEYS = {
    "ja": {"one"},
    "yue": {"one"},
}

I18N_DIR = Path(__file__).resolve().parent.parent / "lib" / "i18n"

# Baseline recorded when the advisory parity gate was introduced
# (before the audit i18n backfill). Locales that still miss keys beyond
# this count are actively degrading against the record and are called
# out; the check itself stays non-blocking either way.
BASELINE_MISSING = {
    "ar": 430, "bn": 430, "de": 430, "es": 430, "fr": 430,
    "hi": 430, "ja": 437, "pt": 430, "yue": 437,
}


def load_catalog(name: str) -> dict:
    path = I18N_DIR / f"{name}.i18n.json"
    with path.open(encoding="utf-8") as f:
        return json.load(f)


def flatten(node, prefix=""):
    """Yield (dotted.key, value) pairs for a nested dict, skipping @docs."""
    for key, value in node.items():
        if key.startswith("@"):
            continue
        dotted = f"{prefix}.{key}" if prefix else key
        if isinstance(value, dict):
            yield from flatten(value, dotted)
        else:
            yield dotted, value


def is_parametrized(value) -> bool:
    return isinstance(value, str) and "{" in value


def main() -> int:
    verbose = "--verbose" in sys.argv

    en = load_catalog("en")
    en_flat = dict(flatten(en))
    # catalogs are named <locale>.i18n.json — strip the suffix for the name
    locales = sorted(
        p.name[: -len(".i18n.json")]
        for p in I18N_DIR.glob("*.i18n.json")
        if p.name != "en.i18n.json"
    )

    total_missing = 0
    print(f"Locale parity check: {len(en_flat)} English keys, "
          f"{len(locales)} locales\n")

    for locale in locales:
        locale_flat = dict(flatten(load_catalog(locale)))
        optional = OPTIONAL_PLURAL_SUBKEYS.get(locale, set())

        # group missing keys by top-level namespace
        missing_by_ns = {}
        type_mismatch = []
        for key, en_value in en_flat.items():
            if key not in locale_flat:
                # `ns.key.one` is optional when the locale's plural set
                # omits "one" — skip it silently.
                ns = key.split(".")[0]
                sub = key.rsplit(".", 1)[-1] if "." in key else ""
                if ns in optional and sub in optional:
                    continue
                missing_by_ns.setdefault(ns, []).append(key)
            elif is_parametrized(en_value) and is_parametrized(
                locale_flat[key]
            ):
                # both parametrized: verify the same {params} survive
                en_params = sorted(set(re.findall(r"\{(\w+)\}", en_value)))
                loc_params = sorted(set(re.findall(r"\{(\w+)\}",
                                                   locale_flat[key])))
                if en_params != loc_params:
                    type_mismatch.append(f"{key}: params {loc_params} "
                                        f"!= EN {en_params}")
            elif type(en_value) is not type(locale_flat[key]):
                type_mismatch.append(f"{key}: "
                                     f"{type(en_value).__name__} vs "
                                     f"{type(locale_flat[key]).__name__}")

        missing_count = sum(len(v) for v in missing_by_ns.values())
        total_missing += missing_count
        baseline = BASELINE_MISSING.get(locale)
        if baseline is None or missing_count > baseline:
            status = "REGRESSED"
        elif missing_count == 0 and not type_mismatch:
            status = "OK"
        else:
            status = "gaps"
        baseline_note = (f" (baseline {baseline}, "
                         f"{'+' if missing_count >= baseline else ''}"
                         f"{missing_count - (baseline or 0)})"
                        if baseline is not None else "")
        print(f"[{locale}] {status}{baseline_note} — "
              f"{len(locale_flat)}/{len(en_flat)} keys, "
              f"{missing_count} missing, "
              f"{len(type_mismatch)} type/param issues")

        if missing_count or type_mismatch:
            for ns in sorted(missing_by_ns):
                keys = missing_by_ns[ns]
                shown = keys if verbose else keys[:10]
                suffix = f" …+{len(keys) - len(shown)} more" \
                    if len(keys) > len(shown) else ""
                print(f"    - {ns}: {len(keys)} missing"
                      f"{suffix}")
                for k in shown:
                    print(f"        {k}")
            for issue in type_mismatch:
                print(f"    ! {issue}")

    print(f"\nTotal missing keys across all locales: {total_missing}")
    print("Note: advisory only — this check never fails the build. "
          "Fill the gaps in the .i18n.json catalogs to reach parity.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
