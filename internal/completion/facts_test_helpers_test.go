package completion

import "github.com/wodeshijieya/bolingcode/internal/evidence"

func Build(_ any, ledger *evidence.Ledger) Report { return BuildFacts(ledger, "", nil) }
