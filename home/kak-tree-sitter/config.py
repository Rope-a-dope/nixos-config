"""Generate a kak-tree-sitter config that uses Helix's prebuilt grammars.

Usage: config.py <kts-default-config.toml> <helix-runtime> <queries-out-dir>

Every language Helix ships highlights for gets a `local` grammar and queries
source, so nothing is fetched or compiled. Languages from KTS's default config
that Helix can't serve keep Kakoune's own highlighter: once the server runs,
KTS removes the default highlighter of every language it knows about.

Helix queries can start with `; inherits: a,b`, which KTS doesn't understand,
so the queries are copied to <queries-out-dir> with those lines expanded.
"""

import json
import os
import re
import sys
import tomllib

default_path, runtime, queries_out = sys.argv[1], sys.argv[2], sys.argv[3]
defaults = tomllib.load(open(default_path, "rb")).get("language", {})

# Helix names that differ from KTS's (language -> (grammar, queries)).
RENAMES = {
    "csharp": ("c-sharp", "c-sharp"),
    "git-commit": ("gitcommit", "git-commit"),
    "markdown.inline": ("markdown_inline", "markdown.inline"),
    "ocaml-interface": ("ocaml_interface", "ocaml-interface"),
    "qmljs": ("qmljs", "qml"),
    # Kakoune gives .html.heex (and, via kakrc, .heex) the `eex` filetype.
    "eex": ("heex", "heex"),
}


def has_grammar(name):
    return os.path.exists(f"{runtime}/grammars/{name}.so")


def has_queries(name):
    return os.path.exists(f"{runtime}/queries/{name}/highlights.scm")


def resolve(lang):
    """Return (grammar, queries) Helix names for a KTS language, or None."""
    if lang in RENAMES:
        grammar, queries = RENAMES[lang]
    else:
        grammar = defaults.get(lang, {}).get("grammar", lang)
        queries = lang
    for candidate in (grammar, grammar.replace("-", "_"), grammar.replace(".", "_")):
        if has_grammar(candidate) and has_queries(queries):
            return candidate, queries
    return None


INHERITS = re.compile(r"^; inherits: *([a-z0-9_,.-]+)$", re.MULTILINE)
QUERY_FILES = ("highlights.scm", "injections.scm", "locals.scm", "textobjects.scm")


def expand(queries, file, seen=()):
    """A Helix query file with its `; inherits:` lines replaced by the parents."""
    path = f"{runtime}/queries/{queries}/{file}"
    if queries in seen or not os.path.exists(path):
        return ""
    text = open(path).read()
    return INHERITS.sub(
        lambda m: "\n".join(expand(p, file, seen + (queries,)) for p in m.group(1).split(",")),
        text,
    )


def write_queries(queries):
    os.makedirs(f"{queries_out}/{queries}", exist_ok=True)
    for file in QUERY_FILES:
        text = expand(queries, file)
        if text:
            with open(f"{queries_out}/{queries}/{file}", "w") as f:
                f.write(text)
    return f"{queries_out}/{queries}"


helix_langs = sorted(os.listdir(f"{runtime}/queries"))
langs = sorted(set(defaults) | set(RENAMES) | set(helix_langs))

out = ["[features]", "highlighting = true", "text_objects = true", ""]
grammars = {}
for lang in langs:
    resolved = resolve(lang)
    if resolved is None:
        if lang in defaults:
            out += [f"[language.{json.dumps(lang)}]", "remove_default_highlighter = false", ""]
        continue
    grammar, queries = resolved
    grammars[grammar] = f"{runtime}/grammars/{grammar}.so"
    out += [
        f"[language.{json.dumps(lang)}]",
        f"grammar = {json.dumps(grammar)}",
        "",
        f"[language.{json.dumps(lang)}.queries.source.local]",
        f"path = {json.dumps(write_queries(queries))}",
        "",
    ]

for grammar, path in sorted(grammars.items()):
    out += [f"[grammar.{json.dumps(grammar)}.source.local]", f"path = {json.dumps(path)}", ""]

print("\n".join(out))
