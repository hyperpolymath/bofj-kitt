// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Jonathan D.A. Jewell (hyperpolymath) <j.d.a.jewell@open.ac.uk>
//
//! provers-core: the byte-level checks the provers engine relies on, with
//! their contracts proven.
//!
//! This file is the shipped source. Its contracts are Pearlite, checked by
//! Creusot (`cargo creusot` in this directory). The contracts, the logic
//! functions and creusot-std itself exist only under `cfg(creusot)`, which
//! only Creusot sets: an ordinary build compiles the plain Rust alone and
//! links no creusot-std (LGPL-2.1-or-later).
//! `verus/lib.rs` is a Verus copy with the same contracts in Verus syntax:
//! Verus cannot read this file, so `tests/mirror.rs` checks that the two
//! copies have the same executable code once the proof annotations are
//! removed. Run both provers with `scripts/rust-proof-check.sh`.
//!
//! Obligations (PROOF-STATUS, Rust lane):
//! 1. bash quoting: `sh_quote` accepts exactly the values with no single
//!    quote and no newline, and then returns `'value'`, which bash reads back
//!    as the literal value.
//! 2. input validators: `is_hex64`, `is_hostname` and `url_host_end` meet
//!    their byte-level specifications.
//! 3. doctor status and exit mapping: only the exact word PRESENT counts as
//!    present, an unknown status counts as unavailable, the counters never
//!    overflow, and the exit code is 1 on any drift, else 3 on anything
//!    unavailable, else 0.
//! 4. KYAML lexical layer: whitespace and comment skipping, `\u` escapes,
//!    surrogate pairs and the I-JSON integer range. The recursive-descent
//!    reader in `kyaml.rs` that builds values from these is tested, not
//!    proven.
//!
//! The code is written with indexed `while` loops and plain comparisons so
//! that both provers accept the same text. Keep it that way: `mirror.rs`
//! compares the two copies token by token.

#![forbid(unsafe_code)]
// Plain comparisons and explicit matches are what both provers read the same
// way; the idiomatic forms (Range::contains, `?` on Option) are not.
#![allow(clippy::manual_range_contains, clippy::question_mark)]

#[cfg(creusot)]
use creusot_std::prelude::*;

pub const QUOTE: u8 = 0x27;
pub const NEWLINE: u8 = 0x0a;
pub const DOT: u8 = 0x2e;
pub const DASH: u8 = 0x2d;

// ─── 1. bash quoting ────────────────────────────────────────────────────────

#[cfg(creusot)]
#[logic(open)]
pub fn quotable(v: Seq<u8>) -> bool {
    pearlite! { forall<i> 0 <= i && i < v.len() ==> v[i] != 0x27u8 && v[i] != 0x0au8 }
}

/// Single-quote `v` for bash. Some exactly when `v` holds no single quote and
/// no newline; the result is then `'` `v` `'`, which bash reads as `v`.
#[cfg_attr(creusot, ensures((result != None) == quotable(v@)))]
#[cfg_attr(creusot, ensures(match result {
    Some(out) => out@ == Seq::singleton(0x27u8).concat(v@).concat(Seq::singleton(0x27u8)),
    None => true,
}))]
pub fn sh_quote(v: &[u8]) -> Option<Vec<u8>> {
    let mut i: usize = 0;
    #[cfg_attr(creusot, invariant(i@ <= v@.len()))]
    #[cfg_attr(creusot, invariant(forall<j> 0 <= j && j < i@ ==> v@[j] != 0x27u8 && v@[j] != 0x0au8))]
    while i < v.len() {
        if v[i] == QUOTE || v[i] == NEWLINE {
            return None;
        }
        i += 1;
    }
    let mut out: Vec<u8> = Vec::new();
    out.push(QUOTE);
    let mut k: usize = 0;
    #[cfg_attr(creusot, invariant(k@ <= v@.len()))]
    #[cfg_attr(creusot, invariant(out@ == Seq::singleton(0x27u8).concat(v@.subsequence(0, k@))))]
    while k < v.len() {
        out.push(v[k]);
        k += 1;
    }
    out.push(QUOTE);
    Some(out)
}

// ─── 2. input validators ────────────────────────────────────────────────────

#[cfg(creusot)]
#[logic(open)]
pub fn is_lower_hex(b: u8) -> bool {
    pearlite! { (0x30u8 <= b && b <= 0x39u8) || (0x61u8 <= b && b <= 0x66u8) }
}

/// 64 lowercase hex digits (a SHA-256 as the manifests write it).
#[cfg_attr(creusot, ensures(result == (v@.len() == 64 && forall<i> 0 <= i && i < v@.len() ==> is_lower_hex(v@[i]))))]
pub fn is_hex64(v: &[u8]) -> bool {
    if v.len() != 64 {
        return false;
    }
    let mut i: usize = 0;
    #[cfg_attr(creusot, invariant(i@ <= v@.len()))]
    #[cfg_attr(creusot, invariant(forall<j> 0 <= j && j < i@ ==> is_lower_hex(v@[j])))]
    while i < v.len() {
        let b = v[i];
        if !((0x30 <= b && b <= 0x39) || (0x61 <= b && b <= 0x66)) {
            return false;
        }
        i += 1;
    }
    true
}

#[cfg(creusot)]
#[logic(open)]
pub fn is_digit(b: u8) -> bool {
    pearlite! { 0x30u8 <= b && b <= 0x39u8 }
}

#[cfg(creusot)]
#[logic(open)]
pub fn is_label_byte(b: u8) -> bool {
    pearlite! { (0x61u8 <= b && b <= 0x7au8) || (0x30u8 <= b && b <= 0x39u8) || b == 0x2du8 }
}

/// The number of bytes since the last dot before position `k` (the length of
/// the label ending at `k`).
#[cfg(creusot)]
#[logic(open)]
#[variant(k)]
pub fn label_run(v: Seq<u8>, k: Int) -> Int {
    pearlite! {
        if k <= 0 { 0 } else if v[k - 1] == 0x2eu8 { 0 } else { label_run(v, k - 1) + 1 }
    }
}

/// A DNS hostname as the environment allowlists take it: lowercase labels
/// of letters, digits and inner hyphens, 1 to 63 bytes each, at least two of
/// them, 253 bytes at most, and not all-numeric (so not an IPv4 address).
#[cfg(creusot)]
#[logic(open)]
pub fn hostname(v: Seq<u8>) -> bool {
    pearlite! {
        1 <= v.len() && v.len() <= 253
        && v[0] != 0x2eu8 && v[0] != 0x2du8
        && v[v.len() - 1] != 0x2eu8 && v[v.len() - 1] != 0x2du8
        && (forall<i> 0 <= i && i < v.len() ==> is_label_byte(v[i]) || v[i] == 0x2eu8)
        && (forall<i> 0 <= i && i + 1 < v.len() && v[i] == 0x2eu8 ==>
                v[i + 1] != 0x2eu8 && v[i + 1] != 0x2du8)
        && (forall<i> 0 <= i && i + 1 < v.len() && v[i] == 0x2du8 ==> v[i + 1] != 0x2eu8)
        && (forall<k> 0 <= k && k <= v.len() ==> label_run(v, k) <= 63)
        && (exists<i> 0 <= i && i < v.len() && v[i] == 0x2eu8)
        && (exists<i> 0 <= i && i < v.len() && v[i] != 0x2eu8 && !is_digit(v[i]))
    }
}

#[cfg_attr(creusot, ensures(result == hostname(v@)))]
pub fn is_hostname(v: &[u8]) -> bool {
    let n = v.len();
    if n == 0 || n > 253 {
        return false;
    }
    if v[0] == DOT || v[0] == DASH || v[n - 1] == DOT || v[n - 1] == DASH {
        return false;
    }
    let mut dot = false;
    let mut alpha = false;
    let mut run: usize = 0;
    let mut i: usize = 0;
    #[cfg_attr(creusot, invariant(i@ <= n@ && n@ == v@.len()))]
    #[cfg_attr(creusot, invariant(forall<j> 0 <= j && j < i@ ==> is_label_byte(v@[j]) || v@[j] == 0x2eu8))]
    #[cfg_attr(creusot, invariant(forall<j> 0 <= j && j < i@ && j + 1 < n@ && v@[j] == 0x2eu8 ==>
        v@[j + 1] != 0x2eu8 && v@[j + 1] != 0x2du8))]
    #[cfg_attr(creusot, invariant(forall<j> 0 <= j && j < i@ && j + 1 < n@ && v@[j] == 0x2du8 ==> v@[j + 1] != 0x2eu8))]
    #[cfg_attr(creusot, invariant(run@ == label_run(v@, i@)))]
    #[cfg_attr(creusot, invariant(forall<k> 0 <= k && k <= i@ ==> label_run(v@, k) <= 63))]
    #[cfg_attr(creusot, invariant(dot == exists<j> 0 <= j && j < i@ && v@[j] == 0x2eu8))]
    #[cfg_attr(creusot, invariant(alpha == exists<j> 0 <= j && j < i@ && v@[j] != 0x2eu8 && !is_digit(v@[j])))]
    while i < n {
        let b = v[i];
        if b == DOT {
            if i + 1 < n && (v[i + 1] == DOT || v[i + 1] == DASH) {
                return false;
            }
            dot = true;
            run = 0;
        } else {
            if !((0x61 <= b && b <= 0x7a) || (0x30 <= b && b <= 0x39) || b == DASH) {
                return false;
            }
            if b == DASH && i + 1 < n && v[i + 1] == DOT {
                return false;
            }
            if !(0x30 <= b && b <= 0x39) {
                alpha = true;
            }
            if run >= 63 {
                return false;
            }
            run += 1;
        }
        i += 1;
    }
    dot && alpha
}

#[cfg(creusot)]
#[logic(open)]
pub fn https_prefix(v: Seq<u8>) -> bool {
    pearlite! {
        v.len() >= 8
        && v[0] == 0x68u8 && v[1] == 0x74u8 && v[2] == 0x74u8 && v[3] == 0x70u8
        && v[4] == 0x73u8 && v[5] == 0x3au8 && v[6] == 0x2fu8 && v[7] == 0x2fu8
    }
}

#[cfg(creusot)]
#[logic(open)]
pub fn host_end(b: u8) -> bool {
    pearlite! { b == 0x2fu8 || b == 0x3au8 || b == 0x3fu8 }
}

/// The host of an `https://` URL is `v[8..e]`: Some(e) exactly when `v` starts
/// with `https://`, where `e` is the first `/`, `:` or `?` after the prefix,
/// or the end of `v`.
#[cfg_attr(creusot, ensures(match result {
    None => !https_prefix(v@),
    Some(e) => https_prefix(v@) && 8 <= e@ && e@ <= v@.len()
        && (forall<j> 8 <= j && j < e@ ==> !host_end(v@[j]))
        && (e@ == v@.len() || host_end(v@[e@])),
}))]
pub fn url_host_end(v: &[u8]) -> Option<usize> {
    if v.len() < 8 {
        return None;
    }
    if !(v[0] == 0x68
        && v[1] == 0x74
        && v[2] == 0x74
        && v[3] == 0x70
        && v[4] == 0x73
        && v[5] == 0x3a
        && v[6] == 0x2f
        && v[7] == 0x2f)
    {
        return None;
    }
    let mut e: usize = 8;
    #[cfg_attr(creusot, invariant(8 <= e@ && e@ <= v@.len()))]
    #[cfg_attr(creusot, invariant(forall<j> 8 <= j && j < e@ ==> !host_end(v@[j])))]
    while e < v.len() {
        let b = v[e];
        if b == 0x2f || b == 0x3a || b == 0x3f {
            return Some(e);
        }
        e += 1;
    }
    Some(e)
}

// ─── 3. doctor status and exit mapping ──────────────────────────────────────

#[cfg(creusot)]
#[logic(open)]
pub fn is_present_word(s: Seq<u8>) -> bool {
    pearlite! {
        s.len() == 7 && s[0] == 0x50u8 && s[1] == 0x52u8 && s[2] == 0x45u8 && s[3] == 0x53u8
        && s[4] == 0x45u8 && s[5] == 0x4eu8 && s[6] == 0x54u8
    }
}

#[cfg(creusot)]
#[logic(open)]
pub fn is_drift_word(s: Seq<u8>) -> bool {
    pearlite! {
        s.len() == 5 && s[0] == 0x44u8 && s[1] == 0x52u8 && s[2] == 0x49u8 && s[3] == 0x46u8
        && s[4] == 0x54u8
    }
}

/// One more, without overflowing: a full counter stays full.
#[cfg_attr(creusot, ensures(result@ == if x@ < 4294967295 { x@ + 1 } else { x@ }))]
pub fn bump(x: u32) -> u32 {
    if x < u32::MAX { x + 1 } else { x }
}

/// Counts of doctor statuses.
#[derive(Debug)]
pub struct Tally {
    pub present: u32,
    pub drift: u32,
    pub unavailable: u32,
}

impl Tally {
    /// Count one status: exactly `PRESENT` and exactly `DRIFT` are themselves;
    /// anything else, an unknown word included, is unavailable.
    #[cfg_attr(creusot, ensures(is_present_word(s@) ==>
        (^self).present@ == (if (*self).present@ < 4294967295 { (*self).present@ + 1 } else { (*self).present@ })
        && (^self).drift == (*self).drift && (^self).unavailable == (*self).unavailable))]
    #[cfg_attr(creusot, ensures(is_drift_word(s@) ==>
        (^self).drift@ == (if (*self).drift@ < 4294967295 { (*self).drift@ + 1 } else { (*self).drift@ })
        && (^self).present == (*self).present && (^self).unavailable == (*self).unavailable))]
    #[cfg_attr(creusot, ensures(!is_present_word(s@) && !is_drift_word(s@) ==>
        (^self).unavailable@ == (if (*self).unavailable@ < 4294967295 { (*self).unavailable@ + 1 } else { (*self).unavailable@ })
        && (^self).present == (*self).present && (^self).drift == (*self).drift))]
    pub fn count(&mut self, s: &[u8]) {
        let present = s.len() == 7
            && s[0] == 0x50
            && s[1] == 0x52
            && s[2] == 0x45
            && s[3] == 0x53
            && s[4] == 0x45
            && s[5] == 0x4e
            && s[6] == 0x54;
        let drift = s.len() == 5
            && s[0] == 0x44
            && s[1] == 0x52
            && s[2] == 0x49
            && s[3] == 0x46
            && s[4] == 0x54;
        if present {
            self.present = bump(self.present);
        } else if drift {
            self.drift = bump(self.drift);
        } else {
            self.unavailable = bump(self.unavailable);
        }
    }

    /// 1 on any drift, else 3 on anything unavailable, else 0.
    #[cfg_attr(creusot, ensures(result@ == if self.drift@ > 0 { 1 } else if self.unavailable@ > 0 { 3 } else { 0 }))]
    pub fn exit_code(&self) -> i32 {
        if self.drift > 0 {
            1
        } else if self.unavailable > 0 {
            3
        } else {
            0
        }
    }
}

// ─── 4. KYAML lexical layer ─────────────────────────────────────────────────

#[cfg(creusot)]
#[logic(open)]
pub fn is_ws(b: u8) -> bool {
    pearlite! { b == 0x20u8 || b == 0x09u8 || b == 0x0au8 || b == 0x0du8 }
}

/// Position `k` lies in a `#` comment that starts at or after `lo`: some `#`
/// at `c` with `lo <= c <= k` and no newline in `c..=k`.
#[cfg(creusot)]
#[logic(open)]
pub fn in_comment(s: Seq<u8>, lo: Int, k: Int) -> bool {
    pearlite! {
        exists<c> lo <= c && c <= k && s[c] == 0x23u8
            && forall<m> c <= m && m <= k ==> s[m] != 0x0au8
    }
}

/// Skip whitespace and `#` comments from `i`. The result is at or after `i`,
/// every byte skipped is whitespace or inside a comment, and the byte at the
/// result (if any) starts neither.
#[cfg_attr(creusot, requires(i@ <= s@.len()))]
#[cfg_attr(creusot, ensures(i@ <= result@ && result@ <= s@.len()))]
#[cfg_attr(creusot, ensures(forall<k> i@ <= k && k < result@ ==> is_ws(s@[k]) || in_comment(s@, i@, k)))]
#[cfg_attr(creusot, ensures(result@ == s@.len() || (!is_ws(s@[result@]) && s@[result@] != 0x23u8)))]
pub fn skip_ws(s: &[u8], i: usize) -> usize {
    let mut p = i;
    #[cfg_attr(creusot, invariant(i@ <= p@ && p@ <= s@.len()))]
    #[cfg_attr(creusot, invariant(forall<k> i@ <= k && k < p@ ==> is_ws(s@[k]) || in_comment(s@, i@, k)))]
    while p < s.len() {
        let c = s[p];
        if c == 0x20 || c == 0x09 || c == 0x0a || c == 0x0d {
            p += 1;
        } else if c == 0x23 {
            #[cfg(creusot)]
            let start = snapshot!(p);
            #[cfg_attr(creusot, invariant((*start)@ <= p@ && p@ <= s@.len() && s@[(*start)@] == 0x23u8))]
            #[cfg_attr(creusot, invariant(forall<m> (*start)@ <= m && m < p@ ==> s@[m] != 0x0au8))]
            #[cfg_attr(creusot, invariant(forall<k> i@ <= k && k < p@ ==> is_ws(s@[k]) || in_comment(s@, i@, k)))]
            while p < s.len() && s[p] != 0x0a {
                p += 1;
            }
        } else {
            return p;
        }
    }
    p
}

#[cfg(creusot)]
#[logic(open)]
pub fn hex_val(b: u8) -> Int {
    pearlite! {
        if 0x30u8 <= b && b <= 0x39u8 { b@ - 0x30 }
        else if 0x61u8 <= b && b <= 0x66u8 { b@ - 0x61 + 10 }
        else { b@ - 0x41 + 10 }
    }
}

#[cfg(creusot)]
#[logic(open)]
pub fn is_hex(b: u8) -> bool {
    pearlite! { (0x30u8 <= b && b <= 0x39u8) || (0x61u8 <= b && b <= 0x66u8) || (0x41u8 <= b && b <= 0x46u8) }
}

/// One hex digit, either case.
#[cfg_attr(creusot, ensures(match result { Some(d) => is_hex(b) && d@ == hex_val(b), None => !is_hex(b) }))]
pub fn hex_digit(b: u8) -> Option<u32> {
    if 0x30 <= b && b <= 0x39 {
        Some((b - 0x30) as u32)
    } else if 0x61 <= b && b <= 0x66 {
        Some((b - 0x61) as u32 + 10)
    } else if 0x41 <= b && b <= 0x46 {
        Some((b - 0x41) as u32 + 10)
    } else {
        None
    }
}

/// The four hex digits of a `\u` escape at `s[i..i+4]`: Some exactly when all
/// four are hex digits (no sign, no other byte), with their value.
#[cfg_attr(creusot, ensures(match result {
    Some(x) => i@ + 4 <= s@.len()
        && is_hex(s@[i@]) && is_hex(s@[i@ + 1]) && is_hex(s@[i@ + 2]) && is_hex(s@[i@ + 3])
        && x@ == 4096 * hex_val(s@[i@]) + 256 * hex_val(s@[i@ + 1]) + 16 * hex_val(s@[i@ + 2]) + hex_val(s@[i@ + 3]),
    None => !(i@ + 4 <= s@.len()
        && is_hex(s@[i@]) && is_hex(s@[i@ + 1]) && is_hex(s@[i@ + 2]) && is_hex(s@[i@ + 3])),
}))]
pub fn hex4(s: &[u8], i: usize) -> Option<u32> {
    if i > s.len() || s.len() - i < 4 {
        return None;
    }
    let a = match hex_digit(s[i]) {
        Some(x) => x,
        None => return None,
    };
    let b = match hex_digit(s[i + 1]) {
        Some(x) => x,
        None => return None,
    };
    let c = match hex_digit(s[i + 2]) {
        Some(x) => x,
        None => return None,
    };
    let d = match hex_digit(s[i + 3]) {
        Some(x) => x,
        None => return None,
    };
    Some(a * 4096 + b * 256 + c * 16 + d)
}

/// A high and a low surrogate combine into the code point they encode, which
/// is always a supplementary-plane scalar value; any other pair is None.
#[cfg_attr(creusot, ensures(match result {
    Some(cp) => 0xD800 <= hi@ && hi@ < 0xDC00 && 0xDC00 <= lo@ && lo@ < 0xE000
        && cp@ == 0x10000 + (hi@ - 0xD800) * 1024 + (lo@ - 0xDC00)
        && 0x10000 <= cp@ && cp@ <= 0x10FFFF,
    None => !(0xD800 <= hi@ && hi@ < 0xDC00 && 0xDC00 <= lo@ && lo@ < 0xE000),
}))]
pub fn surrogate_pair(hi: u32, lo: u32) -> Option<u32> {
    if 0xD800 <= hi && hi < 0xDC00 && 0xDC00 <= lo && lo < 0xE000 {
        Some(0x10000 + (hi - 0xD800) * 1024 + (lo - 0xDC00))
    } else {
        None
    }
}

/// An integer I-JSON can carry exactly: |n| < 2^53.
#[cfg_attr(creusot, ensures(result == (-9007199254740992 < n@ && n@ < 9007199254740992)))]
pub fn ijson_int(n: i64) -> bool {
    -9007199254740992 < n && n < 9007199254740992
}
