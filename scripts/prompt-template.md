# Resume Review Request

- Resume: {{RESUME_PATH}}
- Tier: {{TIER}}
- Experience level: {{LEVEL_FLAG}}
- JD: {{JD_ARG}}

## Task

Invoke the `resume-reviewer-coordinator` agent via the Task tool, passing the parameters above.

When the coordinator returns, output its markdown report VERBATIM to stdout:
- No preamble, no commentary, no code fences
- No extra formatting or summarization

The coordinator, judge, and critic-verifier agents enforce the 9-section contract and retry loop internally — you do not need to restate or verify the format here.

If the coordinator fails, output `ERROR: <reason>` on one line.

Begin immediately.
