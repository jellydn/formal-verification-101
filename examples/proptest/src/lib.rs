//! Two small bugs found with property tests in a real log tool.
//! Build with `--features bug` to get the original, broken code.

/// Log severity. `Unknown` means "the line has no level".
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Severity {
    Unknown,
    Trace,
    Debug,
    Info,
    Warn,
    Error,
    Fatal,
}

impl Severity {
    pub const ALL: [Severity; 7] = [
        Severity::Unknown,
        Severity::Trace,
        Severity::Debug,
        Severity::Info,
        Severity::Warn,
        Severity::Error,
        Severity::Fatal,
    ];

    /// Rank used to compare severities.
    fn rank(self) -> u8 {
        match self {
            // The bug: `Unknown` was declared last, so it sorted above `Fatal`.
            #[cfg(feature = "bug")]
            Severity::Unknown => 7,
            #[cfg(not(feature = "bug"))]
            Severity::Unknown => 0,
            Severity::Trace => 1,
            Severity::Debug => 2,
            Severity::Info => 3,
            Severity::Warn => 4,
            Severity::Error => 5,
            Severity::Fatal => 6,
        }
    }

    /// Should a line with this severity open an incident?
    pub fn is_severe(self) -> bool {
        self.rank() >= Severity::Error.rank()
    }

    /// Keep the higher of two severities.
    pub fn escalate(self, other: Severity) -> Severity {
        if other.rank() > self.rank() { other } else { self }
    }
}

/// Short label for an alert: the first 20 bytes of the text.
pub fn short_label(text: &str) -> &str {
    // The bug: slicing at byte 20 panics inside a multi-byte character.
    #[cfg(feature = "bug")]
    {
        &text[..20.min(text.len())]
    }
    #[cfg(not(feature = "bug"))]
    {
        let mut end = 20.min(text.len());
        while !text.is_char_boundary(end) {
            end -= 1;
        }
        &text[..end]
    }
}
