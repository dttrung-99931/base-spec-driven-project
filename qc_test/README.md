# QC test history

Versioned integration **campaigns** for `/qc-test`. Load only when running `/qc-test`
(or collecting prior flows for `/qc-gen-full-test-flows`).

The campaign root is `qc_test/` unless the active tech pack names another. The `flutter-getx` pack uses `integration_test/qc_test/` because Flutter device tests must live under `integration_test/`.

Campaign layout mirrors the feature pack (stack-neutral folder; stack tooling comes from the tech pack):

```text
qc_test/
  <feature>/                          # pack is specs/features/<feature>/
    v<spec-version>/
      qc_test_N/
        test-flows.md
        plan.md
        integration_test.*            # extension/path per tech pack
  <group>/<feature>/                  # pack is specs/features/<group>/<feature>/
    v<spec-version>/
      qc_test_N/
        test-flows.md
        plan.md
        integration_test.*
```

The group folder has no campaign files. Use the same group as the pack. Search both shapes; if two campaigns share the same leaf name, stop and ask. Flat is the default when the pack is flat.

Stable regression suites live outside this folder (per tech pack / ARCHITECTURE).
