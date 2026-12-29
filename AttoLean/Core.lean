/-!
# A first verified pass

A two-constructor expression core and a constant-folding pass, with a
machine-checked proof that folding preserves evaluation. This is a seed
for the verified-transformation pipeline, not a model of Atto.
-/

namespace AttoLean

inductive Expr where
  | lit : Int → Expr
  | add : Expr → Expr → Expr
  deriving Repr

def Expr.eval : Expr → Int
  | .lit n => n
  | .add a b => a.eval + b.eval

/-- Combine two already-folded operands. -/
def addLit : Expr → Expr → Expr
  | .lit x, .lit y => .lit (x + y)
  | a, b => .add a b

theorem addLit_eval (a b : Expr) : (addLit a b).eval = a.eval + b.eval := by
  cases a <;> cases b <;> rfl

def fold : Expr → Expr
  | .lit n => .lit n
  | .add a b => addLit (fold a) (fold b)

theorem fold_eval : ∀ e : Expr, (fold e).eval = e.eval
  | .lit _ => rfl
  | .add a b => by simp [fold, addLit_eval, fold_eval a, fold_eval b, Expr.eval]

end AttoLean
