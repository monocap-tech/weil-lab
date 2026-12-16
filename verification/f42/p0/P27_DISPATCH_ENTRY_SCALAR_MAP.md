# F42 P27 — archive reconciliation dispatch / exact entry and scalar transfer map

Parent 50bae9ad93037c74a81e43a50c048a58cfdefd2f. P26c interruption frozen; no unchanged payment retry.

## Byte reconciliation
Driver 8c84d222651fe403596b31875bb88477ee1655e4; workflow bea5ea4ab9f525c18fa5b2d6f19bc466a9a25248; launch 2264be081020fd692e8329d193e68c91bba8fe59; run 49687809480. Scope: 8 pinned receiver source/evidence ZIPs and NF707 evidence ZIP, manifest and source equality, strict axiom-log replay, explicit disjoint union of 3318 slots, 14978 reported moment rows, NF707 exact row statements. No fresh Lean replay or bank admission. Stop on mismatch; never infer soundness for complement. Run result not admitted here.

## Entry interface (source-level exact map)
NF707 emitter at 3d3fa66956bef3a63f90ed9b5325141afaf43cb5: nf707AttachNNNActualPayment proves neutralNF674OriginalRowCheck (neutralNF624Lookup nf690OriginalBank (neutralNF624Index nf690OriginalBank)) nf702OriginalInputs.payment (i : Fin 242) = true, i=8..47. This is precisely NF712 hentry, not hpay. Historical run 44633937710 passed 240 audited declarations including the 40 actual entry gates. NF702 first eight projection rows are a distinct recovery lead; no extra row admitted in this pass. NF712 neutralNF712EntryRow_of_original transports this statement to neutralNF629EntryRow. The moment truth hypothesis remains separate.

## NF677 recovered native acceptance and exact bridge
Run 44526752436, four shard jobs and final audit job 135583201453 SUCCESS. Final log confirms 242/242 literal NF639 row gates, 726 inequalities, standard axioms only. Artifact 14533476292, SHA256 d8201576254ece23510ef5dfc6a939007311f7cbeac2140e27b4142b96f49a4a; original manifest efcb46ca6eabeae80d0beb21f8627773d23b71002c26fed82f68f47e56bbf896. Historical literal gates only; artifact bytes not yet audited in this pass.

Pinned original checkout a431f903254000bb5ad8edbc276ccc8599da98f5, WeilDefect/Arithmetic/ActualZetaOriginalPhysicalScalarPaymentReceipts.lean (blob 940de64757930f870e1c1114748d98a4bc3e6fe3) defines NF639PaymentRow.Valid and theorem NF639PaymentRow.gate_to_ref (v.Valid c s i) : v.gate s.S s.Q s.T s.U s.eH s.eV s.r i = c.fastPayGate s i. It also defines neutralNF639Payments_of_receipts, conditional on hp, universal hv, universal hg. No new bridge derivation required. Exact binding obligations: nine numerator fields (defect,col,total,wMass,yMass,rowMass,b,Ay,Dy), literal parameters S,Q,T,U,eH,eV,r and positivity/nonnegativity gate. Shared total/wMass/yMass can be certified once; other fields must match original row objects, not merely cache-valid arithmetic. P25 does not by itself prove literal NF639 receipt equality. NF640 historical lead f76e9d60bdb2633d08b606ae46a493452d438fc0 owns blocked mass/dot receipts. Source-level qualification only; native attachment still pending. Next bounded action: authenticate NF639 source and NF677 audit bytes, recover NF640 exact mass/defect receipts, and compile one literal row Valid + parameter transport to original fastPayGate via existing bridge. Do not rerun 242 scalar inequalities by default or assert universal hpay from historical scalar PASS.

## Limitations
Historical logs and pinned source inspected; P27 byte audit dispatched, pending result. No new mathematical admission. No global bank coverage of moment truth, unconditional NF712 or RH closure.
