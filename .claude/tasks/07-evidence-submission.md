# Task 07 — Evidence Submission

## Agent
`backend-engineer`

## Prompt
Read `CLAUDE.md`. Build evidence submission to Square.

Requirements:
1. POST /disputes/:id/submit-evidence
2. DisputeEvidenceSubmissionService.submit(disputeId): load dispute+payment+evidence, call submitDisputeEvidence per item, map types to Square evidence types, finalize submission
3. Update dispute status to SUBMITTED
4. Handle partial failures — log which pieces failed

## Done When
- All captured evidence uploaded to Square
- Dispute status = SUBMITTED
