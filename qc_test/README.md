# QC test history

Versioned integration **campaigns** for `/qc-test`. Load only when running `/qc-test`
(or collecting prior flows for `/qc-gen-full-test-flows`).

Campaign layout (stack-neutral folder; stack tooling comes from the tech pack):

```text
qc_test/
  <feature>/
    v<spec-version>/
      qc_test_N/
        test-flows.md
        plan.md
        integration_test.*    # extension/path per tech pack
```

Stable regression suites live outside this folder (per tech pack / ARCHITECTURE).
