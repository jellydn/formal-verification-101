use proptest::prelude::*;
use proptest_example::{short_label, Severity};

proptest! {
    // The label is a prefix of the text and at most 20 bytes long.
    #[test]
    fn short_label_is_a_short_prefix(text in "\\PC{0,40}") {
        let label = short_label(&text);
        prop_assert!(text.starts_with(label));
        prop_assert!(label.len() <= 20);
    }
}

// Only 7 values: test every case. For a finite input this is a full proof.
#[test]
fn unknown_is_never_severe() {
    assert!(!Severity::Unknown.is_severe());
}

#[test]
fn escalate_never_returns_unknown_over_a_real_level() {
    for a in Severity::ALL {
        for b in Severity::ALL {
            let got = a.escalate(b);
            if a != Severity::Unknown || b != Severity::Unknown {
                assert_ne!(got, Severity::Unknown, "{a:?} escalate {b:?}");
            }
        }
    }
}
