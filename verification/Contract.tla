---- MODULE Contract ----
\* sync: 423e36588592d9d1a616ee16e4583266955ad21a
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@423e365
\* anchor accepted: verification/model.k:5@423e365
\* anchor post: verification/model.k:5@423e365
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {5,6,10,12}
Observed == {5,6,10,12}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@423e365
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
