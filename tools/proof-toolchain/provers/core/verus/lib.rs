// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Jonathan D.A. Jewell (hyperpolymath) <j.d.a.jewell@open.ac.uk>
//
// provers-core, Verus copy. The shipped source is ../src/lib.rs (Creusot,
// Pearlite contracts). Verus only reads code inside `verus!`, so this file
// repeats the executable code of ../src/lib.rs with the same contracts in
// Verus syntax; ../tests/mirror.rs fails if the executable code of the two
// differs once the proof annotations (spec functions, requires, ensures,
// loop invariants, decreases, ghost and proof code) are removed.
//
// Check: verus --crate-type=lib verus/lib.rs (scripts/rust-proof-check.sh).
// Keep `{` out of contracts and loop invariants (use spec functions instead
// of if or match there), so the mirror check can find each body.

use vstd::prelude::*;

verus! {

pub const QUOTE: u8 = 0x27;
pub const NEWLINE: u8 = 0x0a;
pub const DOT: u8 = 0x2e;
pub const DASH: u8 = 0x2d;

// ─── 1. bash quoting ────────────────────────────────────────────────────────

pub open spec fn quotable(v: Seq<u8>) -> bool {
    forall|i: int| 0 <= i < v.len() ==> v[i] != 0x27u8 && v[i] != 0x0au8
}

pub fn sh_quote(v: &[u8]) -> (result: Option<Vec<u8>>)
    ensures
        result.is_some() == quotable(v@),
        result.is_some() ==> result.unwrap()@ == seq![0x27u8] + v@ + seq![0x27u8],
{
    let mut i: usize = 0;
    while i < v.len()
        invariant
            i <= v@.len(),
            forall|j: int| 0 <= j < i ==> v@[j] != 0x27u8 && v@[j] != 0x0au8,
        decreases v.len() - i,
    {
        if v[i] == QUOTE || v[i] == NEWLINE {
            return None;
        }
        i += 1;
    }
    let mut out: Vec<u8> = Vec::new();
    out.push(QUOTE);
    let mut k: usize = 0;
    while k < v.len()
        invariant
            k <= v@.len(),
            out@ == seq![0x27u8] + v@.subrange(0, k as int),
        decreases v.len() - k,
    {
        out.push(v[k]);
        proof {
            assert(v@.subrange(0, (k + 1) as int) == v@.subrange(0, k as int).push(v@[k as int]));
        }
        k += 1;
    }
    out.push(QUOTE);
    proof {
        assert(v@.subrange(0, v@.len() as int) == v@);
    }
    Some(out)
}

// ─── 2. input validators ────────────────────────────────────────────────────

pub open spec fn is_lower_hex(b: u8) -> bool {
    (0x30u8 <= b && b <= 0x39u8) || (0x61u8 <= b && b <= 0x66u8)
}

pub fn is_hex64(v: &[u8]) -> (result: bool)
    ensures
        result == (v@.len() == 64 && forall|i: int| 0 <= i < v@.len() ==> is_lower_hex(v@[i])),
{
    if v.len() != 64 {
        return false;
    }
    let mut i: usize = 0;
    while i < v.len()
        invariant
            i <= v@.len(),
            v@.len() == 64,
            forall|j: int| 0 <= j < i ==> is_lower_hex(v@[j]),
        decreases v.len() - i,
    {
        let b = v[i];
        if !((0x30 <= b && b <= 0x39) || (0x61 <= b && b <= 0x66)) {
            return false;
        }
        i += 1;
    }
    true
}

pub open spec fn is_digit(b: u8) -> bool {
    0x30u8 <= b && b <= 0x39u8
}

pub open spec fn is_label_byte(b: u8) -> bool {
    (0x61u8 <= b && b <= 0x7au8) || (0x30u8 <= b && b <= 0x39u8) || b == 0x2du8
}

pub open spec fn label_run(v: Seq<u8>, k: int) -> int
    decreases k,
{
    if k <= 0 {
        0
    } else if v[k - 1] == 0x2eu8 {
        0
    } else {
        label_run(v, k - 1) + 1
    }
}

pub open spec fn hostname(v: Seq<u8>) -> bool {
    &&& 1 <= v.len() <= 253
    &&& v[0] != 0x2eu8 && v[0] != 0x2du8
    &&& v[v.len() - 1] != 0x2eu8 && v[v.len() - 1] != 0x2du8
    &&& forall|i: int| 0 <= i < v.len() ==> is_label_byte(v[i]) || v[i] == 0x2eu8
    &&& forall|i: int| #![trigger v[i]] 0 <= i && i + 1 < v.len() && v[i] == 0x2eu8 ==>
            v[i + 1] != 0x2eu8 && v[i + 1] != 0x2du8
    &&& forall|i: int| #![trigger v[i]] 0 <= i && i + 1 < v.len() && v[i] == 0x2du8 ==> v[i + 1] != 0x2eu8
    &&& forall|k: int| 0 <= k <= v.len() ==> label_run(v, k) <= 63
    &&& exists|i: int| 0 <= i < v.len() && v[i] == 0x2eu8
    &&& exists|i: int| 0 <= i < v.len() && v[i] != 0x2eu8 && !is_digit(v[i])
}

pub fn is_hostname(v: &[u8]) -> (result: bool)
    ensures
        result == hostname(v@),
{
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
    while i < n
        invariant
            i <= n && n == v@.len(),
            1 <= n <= 253,
            v@[0] != 0x2eu8 && v@[0] != 0x2du8,
            v@[n - 1] != 0x2eu8 && v@[n - 1] != 0x2du8,
            forall|j: int| 0 <= j < i ==> is_label_byte(v@[j]) || v@[j] == 0x2eu8,
            forall|j: int| #![trigger v@[j]] 0 <= j < i && j + 1 < n && v@[j] == 0x2eu8 ==>
                v@[j + 1] != 0x2eu8 && v@[j + 1] != 0x2du8,
            forall|j: int| #![trigger v@[j]] 0 <= j < i && j + 1 < n && v@[j] == 0x2du8 ==> v@[j + 1] != 0x2eu8,
            run == label_run(v@, i as int),
            forall|k: int| 0 <= k <= i ==> label_run(v@, k) <= 63,
            dot == exists|j: int| 0 <= j < i && v@[j] == 0x2eu8,
            alpha == exists|j: int| 0 <= j < i && v@[j] != 0x2eu8 && !is_digit(v@[j]),
        decreases n - i,
    {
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
                proof {
                    assert(label_run(v@, i + 1) == label_run(v@, i as int) + 1);
                }
                return false;
            }
            run += 1;
        }
        proof {
            assert(forall|k: int| 0 <= k <= i ==> label_run(v@, k) <= 63);
            assert(label_run(v@, i + 1) <= 63);
        }
        i += 1;
    }
    dot && alpha
}

pub open spec fn https_prefix(v: Seq<u8>) -> bool {
    &&& v.len() >= 8
    &&& v[0] == 0x68u8 && v[1] == 0x74u8 && v[2] == 0x74u8 && v[3] == 0x70u8
    &&& v[4] == 0x73u8 && v[5] == 0x3au8 && v[6] == 0x2fu8 && v[7] == 0x2fu8
}

pub open spec fn host_end(b: u8) -> bool {
    b == 0x2fu8 || b == 0x3au8 || b == 0x3fu8
}

pub fn url_host_end(v: &[u8]) -> (result: Option<usize>)
    ensures
        result.is_none() ==> !https_prefix(v@),
        result.is_some() ==> https_prefix(v@) && 8 <= result.unwrap() <= v@.len(),
        result.is_some() ==> forall|j: int| 8 <= j < result.unwrap() ==> !host_end(v@[j]),
        result.is_some() ==> result.unwrap() == v@.len() || host_end(v@[result.unwrap() as int]),
{
    if v.len() < 8 {
        return None;
    }
    if !(v[0] == 0x68 && v[1] == 0x74 && v[2] == 0x74 && v[3] == 0x70
        && v[4] == 0x73 && v[5] == 0x3a && v[6] == 0x2f && v[7] == 0x2f)
    {
        return None;
    }
    let mut e: usize = 8;
    while e < v.len()
        invariant
            8 <= e <= v@.len(),
            https_prefix(v@),
            forall|j: int| 8 <= j < e ==> !host_end(v@[j]),
        decreases v.len() - e,
    {
        let b = v[e];
        if b == 0x2f || b == 0x3a || b == 0x3f {
            return Some(e);
        }
        e += 1;
    }
    Some(e)
}

// ─── 3. doctor status and exit mapping ──────────────────────────────────────

pub open spec fn is_present_word(s: Seq<u8>) -> bool {
    &&& s.len() == 7
    &&& s[0] == 0x50u8 && s[1] == 0x52u8 && s[2] == 0x45u8 && s[3] == 0x53u8
    &&& s[4] == 0x45u8 && s[5] == 0x4eu8 && s[6] == 0x54u8
}

pub open spec fn is_drift_word(s: Seq<u8>) -> bool {
    &&& s.len() == 5
    &&& s[0] == 0x44u8 && s[1] == 0x52u8 && s[2] == 0x49u8 && s[3] == 0x46u8 && s[4] == 0x54u8
}

pub open spec fn bumped(x: u32) -> int {
    if x < 4294967295 {
        x + 1
    } else {
        x as int
    }
}

pub fn bump(x: u32) -> (result: u32)
    ensures
        result == bumped(x),
{
    if x < u32::MAX { x + 1 } else { x }
}

pub struct Tally {
    pub present: u32,
    pub drift: u32,
    pub unavailable: u32,
}

pub open spec fn exit_spec(drift: u32, unavailable: u32) -> int {
    if drift > 0 {
        1
    } else if unavailable > 0 {
        3
    } else {
        0
    }
}

impl Tally {
    pub fn count(&mut self, s: &[u8])
        ensures
            is_present_word(s@) ==> final(self).present == bumped(old(self).present)
                && final(self).drift == old(self).drift && final(self).unavailable == old(self).unavailable,
            is_drift_word(s@) ==> final(self).drift == bumped(old(self).drift)
                && final(self).present == old(self).present && final(self).unavailable == old(self).unavailable,
            !is_present_word(s@) && !is_drift_word(s@) ==> final(self).unavailable == bumped(old(self).unavailable)
                && final(self).present == old(self).present && final(self).drift == old(self).drift,
    {
        let present = s.len() == 7 && s[0] == 0x50 && s[1] == 0x52 && s[2] == 0x45
            && s[3] == 0x53 && s[4] == 0x45 && s[5] == 0x4e && s[6] == 0x54;
        let drift = s.len() == 5 && s[0] == 0x44 && s[1] == 0x52 && s[2] == 0x49
            && s[3] == 0x46 && s[4] == 0x54;
        if present {
            self.present = bump(self.present);
        } else if drift {
            self.drift = bump(self.drift);
        } else {
            self.unavailable = bump(self.unavailable);
        }
    }

    pub fn exit_code(&self) -> (result: i32)
        ensures
            result == exit_spec(self.drift, self.unavailable),
    {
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

pub open spec fn is_ws(b: u8) -> bool {
    b == 0x20u8 || b == 0x09u8 || b == 0x0au8 || b == 0x0du8
}

pub open spec fn in_comment(s: Seq<u8>, lo: int, k: int) -> bool {
    exists|c: int| lo <= c <= k && s[c] == 0x23u8
        && forall|m: int| c <= m <= k ==> s[m] != 0x0au8
}

pub fn skip_ws(s: &[u8], i: usize) -> (result: usize)
    requires
        i <= s@.len(),
    ensures
        i <= result <= s@.len(),
        forall|k: int| i <= k < result ==> is_ws(s@[k]) || in_comment(s@, i as int, k),
        result == s@.len() || (!is_ws(s@[result as int]) && s@[result as int] != 0x23u8),
{
    let mut p = i;
    while p < s.len()
        invariant
            i <= p <= s@.len(),
            forall|k: int| i <= k < p ==> is_ws(s@[k]) || in_comment(s@, i as int, k),
        decreases s.len() - p,
    {
        let c = s[p];
        if c == 0x20 || c == 0x09 || c == 0x0a || c == 0x0d {
            p += 1;
        } else if c == 0x23 {
            let ghost start = p;
            while p < s.len() && s[p] != 0x0a
                invariant
                    i <= start <= p <= s@.len(),
                    s@[start as int] == 0x23u8,
                    forall|m: int| start <= m < p ==> s@[m] != 0x0au8,
                    forall|k: int| i <= k < p ==> is_ws(s@[k]) || in_comment(s@, i as int, k),
                decreases s.len() - p,
            {
                proof {
                    assert(forall|m: int| start <= m <= p ==> s@[m] != 0x0au8);
                    assert(in_comment(s@, i as int, p as int));
                }
                p += 1;
            }
        } else {
            return p;
        }
    }
    p
}

pub open spec fn is_hex(b: u8) -> bool {
    (0x30u8 <= b && b <= 0x39u8) || (0x61u8 <= b && b <= 0x66u8) || (0x41u8 <= b && b <= 0x46u8)
}

pub open spec fn hex_val(b: u8) -> int {
    if 0x30u8 <= b && b <= 0x39u8 {
        b - 0x30
    } else if 0x61u8 <= b && b <= 0x66u8 {
        b - 0x61 + 10
    } else {
        b - 0x41 + 10
    }
}

pub fn hex_digit(b: u8) -> (result: Option<u32>)
    ensures
        result.is_some() == is_hex(b),
        result.is_some() ==> result.unwrap() == hex_val(b),
{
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

pub open spec fn hex4_ok(s: Seq<u8>, i: int) -> bool {
    &&& i + 4 <= s.len()
    &&& is_hex(s[i]) && is_hex(s[i + 1]) && is_hex(s[i + 2]) && is_hex(s[i + 3])
}

pub open spec fn hex4_val(s: Seq<u8>, i: int) -> int {
    4096 * hex_val(s[i]) + 256 * hex_val(s[i + 1]) + 16 * hex_val(s[i + 2]) + hex_val(s[i + 3])
}

pub fn hex4(s: &[u8], i: usize) -> (result: Option<u32>)
    ensures
        result.is_some() == hex4_ok(s@, i as int),
        result.is_some() ==> result.unwrap() == hex4_val(s@, i as int),
{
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

pub open spec fn is_pair(hi: u32, lo: u32) -> bool {
    0xD800 <= hi < 0xDC00 && 0xDC00 <= lo < 0xE000
}

pub fn surrogate_pair(hi: u32, lo: u32) -> (result: Option<u32>)
    ensures
        result.is_some() == is_pair(hi, lo),
        result.is_some() ==> result.unwrap() == 0x10000 + (hi - 0xD800) * 1024 + (lo - 0xDC00),
        result.is_some() ==> 0x10000 <= result.unwrap() <= 0x10FFFF,
{
    if 0xD800 <= hi && hi < 0xDC00 && 0xDC00 <= lo && lo < 0xE000 {
        Some(0x10000 + (hi - 0xD800) * 1024 + (lo - 0xDC00))
    } else {
        None
    }
}

pub fn ijson_int(n: i64) -> (result: bool)
    ensures
        result == (-9007199254740992 < n && n < 9007199254740992),
{
    -9007199254740992 < n && n < 9007199254740992
}

} // verus!
