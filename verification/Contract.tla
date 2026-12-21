---- MODULE Contract ----
\* sync: 819c63c872205b7996119cef4065ea8c72cbbc64
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@819c63c
\* anchor accepted: verification/model.k:5@819c63c
\* anchor post: verification/model.k:5@819c63c
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {5,6,10,12}
Observed == {5,6,10,12}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@819c63c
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
