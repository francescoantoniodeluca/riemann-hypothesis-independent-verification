import ClayStatement
import Main

theorem clayRiemann : ClayAudit.Statement :=
  ClayAudit.matchesMathlib.mpr riemannHypothesis

#print axioms clayRiemann
