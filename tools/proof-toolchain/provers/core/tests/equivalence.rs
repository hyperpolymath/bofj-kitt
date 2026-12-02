// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Jonathan D.A. Jewell (hyperpolymath) <j.d.a.jewell@open.ac.uk>
//
//! The proven core against the engine code it replaced. The proofs show the
//! core meets its specifications; these tests show the specifications say
//! what the engine already did, by exhaustive comparison on small inputs
//! and on the boundary cases. The `old_*` functions are the engine's code
//! as of ca295d6 (render.rs, doctor.rs, kyaml.rs), kept here as the
//! reference.
//!
//! One difference is intended and asserted: the old `\u` reader used
//! `u32::from_str_radix`, which accepts a leading `+`, so `\u+abc` was read
//! as U+0ABC. JSON and KYAML allow only four hex digits; the core rejects it.

use provers_core as core;

fn old_q(v: &str) -> Option<String> {
    if v.contains('\'') || v.contains('\n') {
        return None;
    }
    Some(format!("'{v}'"))
}

fn old_is_hex64(v: &str) -> bool {
    v.len() == 64
        && v.bytes()
            .all(|b| b.is_ascii_hexdigit() && !b.is_ascii_uppercase())
}

fn old_is_hostname(h: &str) -> bool {
    !h.is_empty()
        && h.len() <= 253
        && h.contains('.')
        && h.split('.').all(|l| {
            !l.is_empty()
                && l.len() <= 63
                && !l.starts_with('-')
                && !l.ends_with('-')
                && l.bytes()
                    .all(|b| b.is_ascii_lowercase() || b.is_ascii_digit() || b == b'-')
        })
        && !h.split('.').all(|l| l.bytes().all(|b| b.is_ascii_digit()))
}

fn old_url_host(url: &str) -> Option<&str> {
    url.strip_prefix("https://")?.split(['/', ':', '?']).next()
}

fn old_count(t: &mut (u32, u32, u32), status: &str) {
    match status {
        "PRESENT" => t.0 += 1,
        "DRIFT" => t.1 += 1,
        _ => t.2 += 1,
    }
}

fn old_exit(t: (u32, u32, u32)) -> i32 {
    if t.1 > 0 {
        1
    } else if t.2 > 0 {
        3
    } else {
        0
    }
}

fn old_ws(s: &[u8], mut i: usize) -> usize {
    while let Some(&c) = s.get(i) {
        match c {
            b' ' | b'\t' | b'\n' | b'\r' => i += 1,
            b'#' => {
                while let Some(&c) = s.get(i) {
                    if c == b'\n' {
                        break;
                    }
                    i += 1;
                }
            }
            _ => break,
        }
    }
    i
}

fn old_hex4(s: &[u8], i: usize) -> Option<u32> {
    let h = s.get(i..i + 4)?;
    u32::from_str_radix(std::str::from_utf8(h).unwrap_or("x"), 16).ok()
}

fn old_pair(hi: u32, lo: u32) -> Option<u32> {
    if !(0xD800..0xDC00).contains(&hi) || !(0xDC00..0xE000).contains(&lo) {
        return None;
    }
    Some(0x10000 + ((hi - 0xD800) << 10) + (lo - 0xDC00))
}

/// Every string of length 0..=max over the alphabet.
fn all_strings(alphabet: &[u8], max: usize) -> Vec<Vec<u8>> {
    let mut out = vec![Vec::new()];
    let mut layer = vec![Vec::new()];
    for _ in 0..max {
        let mut next = Vec::new();
        for s in &layer {
            for &c in alphabet {
                let mut t = s.clone();
                t.push(c);
                next.push(t);
            }
        }
        out.extend(next.iter().cloned());
        layer = next;
    }
    out
}

#[test]
fn quoting() {
    for s in all_strings(b"a '\n\\\"$", 5) {
        let st = std::str::from_utf8(&s).unwrap();
        let new = core::sh_quote(&s).map(|v| String::from_utf8(v).unwrap());
        assert_eq!(new, old_q(st), "{st:?}");
    }
}

#[test]
fn hex64() {
    let base = b"0123456789abcdef".repeat(4);
    assert!(core::is_hex64(&base) && old_is_hex64(std::str::from_utf8(&base).unwrap()));
    for pos in [0, 31, 63] {
        for &c in b"09afgAF/:`@G \n" {
            let mut s = base.clone();
            s[pos] = c;
            assert_eq!(
                core::is_hex64(&s),
                old_is_hex64(std::str::from_utf8(&s).unwrap())
            );
        }
    }
    for n in [0, 1, 63, 65, 128] {
        let s = vec![b'a'; n];
        assert_eq!(
            core::is_hex64(&s),
            old_is_hex64(std::str::from_utf8(&s).unwrap())
        );
    }
}

#[test]
fn hostnames_exhaustive_to_seven_bytes() {
    for s in all_strings(b"a0-.A_", 7) {
        let st = std::str::from_utf8(&s).unwrap();
        assert_eq!(core::is_hostname(&s), old_is_hostname(st), "{st:?}");
    }
}

#[test]
fn hostnames_at_the_length_limits() {
    let label = |n: usize| "a".repeat(n);
    let mut cases = Vec::new();
    for n in [62, 63, 64] {
        cases.push(format!("{}.io", label(n)));
        cases.push(format!("io.{}", label(n)));
        cases.push(format!("x.{}.io", label(n)));
    }
    // 253 and 254 bytes in total, labels of 63.
    let four = [label(63), label(63), label(63), label(61)].join(".");
    cases.push(four.clone());
    cases.push(format!("{four}a"));
    cases.push(format!("{}.{}", "1".repeat(3), "2".repeat(3)));
    cases.push("1.2.3.4".into());
    cases.push("1.2.3.a4".into());
    for c in &cases {
        assert_eq!(
            core::is_hostname(c.as_bytes()),
            old_is_hostname(c),
            "{c} ({} bytes)",
            c.len()
        );
    }
}

#[test]
fn url_hosts() {
    for tail in all_strings(b"a/:?.", 5) {
        for prefix in ["https://", "http://", "https:/", "HTTPS://", ""] {
            let mut s = prefix.as_bytes().to_vec();
            s.extend_from_slice(&tail);
            let st = std::str::from_utf8(&s).unwrap();
            let new = core::url_host_end(&s).map(|e| &st[8..e]);
            assert_eq!(new, old_url_host(st), "{st:?}");
        }
    }
}

#[test]
fn doctor_mapping() {
    let words = [
        "PRESENT",
        "DRIFT",
        "UNAVAILABLE",
        "present",
        "PRESENT ",
        "",
        "DRIFTS",
        "PRESEN",
    ];
    for a in words {
        for b in words {
            let mut t = core::Tally {
                present: 0,
                drift: 0,
                unavailable: 0,
            };
            let mut o = (0, 0, 0);
            for w in [a, b] {
                t.count(w.as_bytes());
                old_count(&mut o, w);
            }
            assert_eq!((t.present, t.drift, t.unavailable), o, "{a:?} {b:?}");
            assert_eq!(t.exit_code(), old_exit(o));
        }
    }
    // A full counter stays full where the old one would overflow.
    let mut t = core::Tally {
        present: u32::MAX,
        drift: 0,
        unavailable: 0,
    };
    t.count(b"PRESENT");
    assert_eq!(t.present, u32::MAX);
}

#[test]
fn whitespace_and_comments_exhaustive_to_six_bytes() {
    for s in all_strings(b" \t\n\r#a", 6) {
        for i in 0..=s.len() {
            assert_eq!(core::skip_ws(&s, i), old_ws(&s, i), "{s:?} from {i}");
        }
    }
}

#[test]
fn unicode_escapes() {
    for s in all_strings(b"09afAFg+- ", 4) {
        let old = old_hex4(&s, 0);
        let new = core::hex4(&s, 0);
        if s.first() == Some(&b'+') && old.is_some() {
            assert_eq!(new, None, "{s:?}: a signed escape must be rejected");
        } else {
            assert_eq!(new, old, "{s:?}");
        }
    }
    assert_eq!(
        old_hex4(b"+0af", 0),
        Some(0xaf),
        "the old reader took a sign"
    );
    assert_eq!(core::hex4(b"\\u00e9", 2), Some(0xe9));
    assert_eq!(core::hex4(b"00e", 0), None);
    assert_eq!(core::hex4(b"00e9", 5), None);
}

#[test]
fn surrogate_pairs() {
    for hi in 0xD7F0..=0xDC10u32 {
        for lo in (0xDBF0..=0xE010u32)
            .step_by(7)
            .chain([0xDC00, 0xDFFF, 0xE000])
        {
            let new = core::surrogate_pair(hi, lo);
            assert_eq!(new, old_pair(hi, lo), "{hi:x} {lo:x}");
            if let Some(cp) = new {
                assert!(char::from_u32(cp).is_some());
            }
        }
    }
}

#[test]
fn ijson_integers() {
    for n in [
        0,
        1,
        -1,
        (1i64 << 53) - 1,
        1 << 53,
        -(1i64 << 53) + 1,
        -(1 << 53),
        i64::MAX,
        i64::MIN,
    ] {
        assert_eq!(core::ijson_int(n), n.unsigned_abs() < (1u64 << 53), "{n}");
    }
}
