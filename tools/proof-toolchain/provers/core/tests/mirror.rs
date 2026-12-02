// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Jonathan D.A. Jewell (hyperpolymath) <j.d.a.jewell@open.ac.uk>
//
//! The Verus copy (verus/lib.rs) must hold the same executable code as the
//! shipped Creusot source (src/lib.rs), so that Verus's proof is a proof of
//! the code the engine runs. Both files are reduced to their executable
//! tokens and compared:
//!
//! * src/lib.rs loses its attributes (the `cfg_attr(creusot, ...)` Pearlite
//!   contracts, loop invariants and variants), every item or statement
//!   under `#[cfg(creusot)]` (logic functions, the creusot-std import,
//!   snapshot bindings), and `use` items;
//! * verus/lib.rs loses the `verus!` wrapper, `use` items, `spec` functions,
//!   `requires`/`ensures`/`invariant`/`decreases` clauses, `proof { }`
//!   blocks and `let ghost` bindings, and a named return `-> (r: T)` becomes
//!   `-> T`.
//!
//! What remains (constants, executable functions, the struct and its impl)
//! must be identical token for token.

use std::path::Path;

fn read(rel: &str) -> String {
    let p = Path::new(env!("CARGO_MANIFEST_DIR")).join(rel);
    std::fs::read_to_string(&p).unwrap_or_else(|e| panic!("{}: {e}", p.display()))
}

/// Line comments removed; tokens are identifiers/numbers or single punctuation
/// characters. Neither file has block comments or string literals.
fn tokens(src: &str) -> Vec<String> {
    let mut out = Vec::new();
    for line in src.lines() {
        let code = match line.find("//") {
            Some(i) => &line[..i],
            None => line,
        };
        let mut word = String::new();
        for ch in code.chars() {
            if ch.is_alphanumeric() || ch == '_' {
                word.push(ch);
            } else {
                if !word.is_empty() {
                    out.push(std::mem::take(&mut word));
                }
                if !ch.is_whitespace() {
                    out.push(ch.to_string());
                }
            }
        }
        if !word.is_empty() {
            out.push(word);
        }
    }
    out
}

/// Index just past the group opened at `t[i]` (`(`, `[` or `{`).
fn close(t: &[String], i: usize) -> usize {
    let mut depth = 0i32;
    let mut j = i;
    while j < t.len() {
        match t[j].as_str() {
            "(" | "[" | "{" => depth += 1,
            ")" | "]" | "}" => {
                depth -= 1;
                if depth == 0 {
                    return j + 1;
                }
            }
            _ => {}
        }
        j += 1;
    }
    panic!("unbalanced group at token {i}");
}

/// Index of the next `{` (or `;` when `semi`) outside parentheses and brackets.
fn next_open(t: &[String], mut j: usize, semi: bool) -> usize {
    while j < t.len() {
        match t[j].as_str() {
            "(" | "[" => j = close(t, j),
            "{" => return j,
            ";" if semi => return j,
            _ => j += 1,
        }
    }
    panic!("no body after token {j}");
}

/// Skip an item from `t[i]` to the end of its `{}` body or its `;`.
fn skip_item(t: &[String], i: usize) -> usize {
    let j = next_open(t, i, true);
    if t[j] == ";" { j + 1 } else { close(t, j) }
}

fn is(t: &[String], i: usize, s: &str) -> bool {
    t.get(i).map(String::as_str) == Some(s)
}

pub fn creusot_exec(src: &str) -> Vec<String> {
    let t = tokens(src);
    let mut out = Vec::new();
    let mut i = 0;
    let mut logic_next = false;
    while i < t.len() {
        if is(&t, i, "#") && (is(&t, i + 1, "[") || (is(&t, i + 1, "!") && is(&t, i + 2, "["))) {
            let open = if is(&t, i + 1, "[") { i + 1 } else { i + 2 };
            let end = close(&t, open);
            if is(&t, open + 1, "logic") {
                logic_next = true;
            }
            // #[cfg(creusot)]: the item or statement after it is proof-only.
            let cfg_creusot = is(&t, open + 1, "cfg")
                && is(&t, open + 2, "(")
                && is(&t, open + 3, "creusot")
                && is(&t, open + 4, ")")
                && end == open + 6;
            i = if cfg_creusot { skip_item(&t, end) } else { end };
        } else if is(&t, i, "use") {
            i = skip_item(&t, i);
        } else if logic_next && (is(&t, i, "pub") || is(&t, i, "fn")) {
            logic_next = false;
            i = skip_item(&t, i);
        } else if is(&t, i, "let") && is(&t, i + 2, "=") && is(&t, i + 3, "snapshot") {
            i = next_open(&t, i, true) + 1;
        } else {
            out.push(t[i].clone());
            i += 1;
        }
    }
    out
}

pub fn verus_exec(src: &str) -> Vec<String> {
    let t = tokens(src);
    // The verus! { ... } wrapper.
    let start = (0..t.len())
        .find(|&i| is(&t, i, "verus") && is(&t, i + 1, "!") && is(&t, i + 2, "{"))
        .expect("no verus! block");
    let end = close(&t, start + 2) - 1;
    let t: Vec<String> = t[start + 3..end].to_vec();
    let mut out = Vec::new();
    let mut i = 0;
    while i < t.len() {
        let w = t[i].as_str();
        if w == "use"
            || (w == "pub" && is(&t, i + 1, "open") && is(&t, i + 2, "spec"))
            || (w == "pub" && is(&t, i + 1, "spec"))
            || w == "spec"
        {
            i = skip_item(&t, i);
        } else if matches!(
            w,
            "requires" | "ensures" | "invariant" | "decreases" | "recommends"
        ) {
            i = next_open(&t, i, false);
        } else if w == "proof" && is(&t, i + 1, "{") {
            i = close(&t, i + 1);
        } else if w == "let" && is(&t, i + 1, "ghost") {
            i = next_open(&t, i, true) + 1;
        } else if w == "-" && is(&t, i + 1, ">") && is(&t, i + 2, "(") && is(&t, i + 4, ":") {
            let after = close(&t, i + 2);
            out.push("-".into());
            out.push(">".into());
            out.extend(t[i + 5..after - 1].iter().cloned());
            i = after;
        } else {
            out.push(t[i].clone());
            i += 1;
        }
    }
    out
}

fn first_difference(a: &[String], b: &[String]) -> Option<String> {
    let n = a.len().min(b.len());
    let at = (0..n)
        .find(|&k| a[k] != b[k])
        .or(if a.len() == b.len() { None } else { Some(n) })?;
    let ctx = |v: &[String]| v[at.saturating_sub(12)..(at + 12).min(v.len())].join(" ");
    Some(format!(
        "executable code differs at token {at}:\n  src/lib.rs:   {}\n  verus/lib.rs: {}",
        ctx(a),
        ctx(b)
    ))
}

#[test]
fn verus_copy_has_the_shipped_code() {
    let c = creusot_exec(&read("src/lib.rs"));
    let v = verus_exec(&read("verus/lib.rs"));
    assert!(
        c.len() > 500,
        "suspiciously little executable code: {} tokens",
        c.len()
    );
    if let Some(d) = first_difference(&c, &v) {
        panic!("{d}");
    }
}

#[test]
fn a_changed_line_of_code_is_caught() {
    let v = read("verus/lib.rs");
    let c = creusot_exec(&read("src/lib.rs"));
    for (from, to) in [
        ("if run >= 63 {", "if run >= 64 {"),
        ("    dot && alpha\n", "    dot\n"),
        ("Some(a * 4096 + b * 256", "Some(a * 4096 + b * 255"),
        (
            "        } else if self.unavailable > 0 {",
            "        } else if self.present > 0 {",
        ),
    ] {
        assert!(v.contains(from), "mutation site gone: {from}");
        let m = v.replacen(from, to, 1);
        assert!(
            first_difference(&c, &verus_exec(&m)).is_some(),
            "not caught: {from} -> {to}"
        );
    }
}

#[test]
fn a_changed_contract_is_not_code() {
    // Contracts and invariants may differ in syntax; they are not compared.
    let v = read("verus/lib.rs").replacen("i <= v@.len(),", "i <= v@.len() + 0,", 1);
    let c = creusot_exec(&read("src/lib.rs"));
    assert!(first_difference(&c, &verus_exec(&v)).is_none());
}
