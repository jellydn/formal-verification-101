/-
A Lean 4 version of the selection rule from the Anneal trial.
A row is selected when its level allows it and the idle time passes the gate.
The theorems are the spec. `lake build` fails if any proof is wrong.
-/

inductive Level where
  | none | careful | balanced | aggressive
  deriving DecidableEq, Repr

structure Gates where
  carefulOn : Bool
  carefulH : Nat
  balancedOn : Bool
  balancedH : Nat
  aggressiveOn : Bool
  aggressiveH : Nat

def anyGate (g : Gates) : Bool :=
  g.carefulOn || g.balancedOn || g.aggressiveOn

def isSelected (locked : Bool) (g : Gates) (idleH : Nat) (level : Level) : Bool :=
  if locked || !anyGate g then false
  else
    let careful := g.carefulOn && decide (idleH ≥ g.carefulH)
    let balanced := g.balancedOn && decide (idleH ≥ g.balancedH)
    let aggressive := g.aggressiveOn && decide (idleH ≥ g.aggressiveH)
    match level with
    | .none => false
    | .careful => careful
    | .balanced => careful || balanced
    | .aggressive => careful || balanced || aggressive

/-- A locked row is never selected. -/
theorem locked_never_selected (g : Gates) (h : Nat) (l : Level) :
    isSelected true g h l = false := by
  simp [isSelected]

/-- A row with no gate on is never selected. -/
theorem no_gate_never_selected (g : Gates) (h : Nat) (l : Level) (locked : Bool)
    (hg : anyGate g = false) : isSelected locked g h l = false := by
  simp [isSelected, hg]

/-- Level `none` selects nothing. -/
theorem none_selects_nothing (locked : Bool) (g : Gates) (h : Nat) :
    isSelected locked g h .none = false := by
  unfold isSelected; split <;> rfl

/-- Careful ⊆ Balanced: a higher level selects at least what the lower one does. -/
theorem careful_le_balanced (locked : Bool) (g : Gates) (h : Nat) :
    isSelected locked g h .careful = true → isSelected locked g h .balanced = true := by
  unfold isSelected; split <;> simp_all

/-- Balanced ⊆ Aggressive. -/
theorem balanced_le_aggressive (locked : Bool) (g : Gates) (h : Nat) :
    isSelected locked g h .balanced = true → isSelected locked g h .aggressive = true := by
  unfold isSelected; split <;> simp_all
