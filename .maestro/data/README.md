# Test data

Keep test data separate from test steps. Do not commit real OTPs, passwords,
production MSISDNs, personal data, tokens, or other secrets to Git.

Recommended approach:
- use dedicated STG test accounts;
- pass sensitive values at runtime through environment variables / CI secrets;
- keep only non-sensitive data descriptions and data requirements in this folder.

Example runtime variable (adapt to the flow that consumes it):

```bash
maestro test -e TEST_MSISDN="$TEST_MSISDN" .maestro/flows/regression/auth/
```
