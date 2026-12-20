---- MODULE Contract ----
\* sync: 480e02e91425fac9c3acf307919f9f702b697628
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@480e02e
\* anchor accepted: verification/model.k:5@480e02e
\* anchor post: verification/model.k:5@480e02e
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {21,22}
Observed == {21,22}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@480e02e
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
