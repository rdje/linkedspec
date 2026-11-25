# Maintained reference admissions

The files in `reference-admissions/` are approval inputs. Each line identifies
one canonical reference, its owning task leaf and the approved content's
SHA-256, separated by tabs. Each filename selects a surface from `routes.jsonl`.
Within a file, keep paths in lexical order and use at most 128 rows and 64 KiB.
The checker derives the candidate's membership, fingerprints and document
sizes from the index during commits and from the worktree during preparation.

Before staging a changed maintained reference, run:

```sh
bash tools/run_python_project_data.sh tools/update_reference_scope.py --owner <leaf-id>
```

Each proposed row starts with its surface name. Review the path and fingerprint
against the intended edit. Enter the last three columns in that surface's source
file, replacing the previous row for an existing path. The selected leaf owns
changed content. An unchanged path retains its existing owner. Removal requires
its own preservation review. Run `tools/check_reference_scope.py` through the
managed Python wrapper to verify the candidate.

`JULIA-STARTUP-READING.2.29` retained the approved path, owner and fingerprint
inputs from the previous ADR0139 scope store. Its adoption boundary was
`0db5e9e87b7c1cfaf09936b9629974787038f5e3`. The migration checker compares the
new source inputs with the immediate predecessor's accepted approvals. Subsequent
checks require only the current source declarations and Git's candidate view.
Derived indexes under the former `reference-scope/` directory are ignored and
rejected by the Git artifact gate. Published history retains its separate repair
owner.
