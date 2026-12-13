# DoorGo v1.1.2-ui.3 correction report

December 13, 2026. Ready for final owner acceptance. Production release held.

Direct isolated Preview: https://doorgo-new-i7vqsbqyy-bigbthebuilder-hues-projects.vercel.app

Vercel dpl_5xrRwpui6nKSpTSn99pHXzdmQi9n: READY, non-Production staging target (Preview), runtime acceptance efc1377633080da3daae1c18ba2fe23abe1664a9. Development implementation fcbb2b33398b6d782c862f276bf461667b693b87. Final documentation successors preserve this runtime without redeploying.

## Corrections

- Admin: shared recognizable Save controls, purple modified fields and saved-value comparison. Reverting removes highlighting. Section/record/app navigation offers Save and continue, Discard changes and Cancel; native browser exit warning remains. Successful saves clear indicators; failed saves retain edits. Action-state forms dispatch explicitly to prevent React automatic resets. Existing validation, explicit saving and permissions are preserved. Holidays now draft their On/Off choice until Save Holiday. Existing credential-clearing behavior is retained.
- Jobs: canonical validation precedes hours confirmation/additional dates. Exact line and field explanations, direct line selection, first-field focus and invalid styling guide correction. Header and unapplied door edits survive validation failure. Corrected lines clear their diagnostics. No production calculator/allocation changes. DG-000010 owner acceptance is reused; no real customer save was repeated.
- Calendar: removed the persistent completed-production reopen/delete instruction. Existing completed-production restrictions and relevant action feedback remain.

## Verification

Passed: TypeScript; production build; scoped lint with zero errors; whitespace; canonical line diagnostic/server-path/edit-preservation unit tests; acceptance isolation boundary verifier. Calculation, geometry, allocation, hours-review server and Supabase sources compare unchanged to accepted ui.2.

Hosted synthetic browser observations: Working Days successful save retained Saturday and cleared dirty/highlight state; failed save retained Saturday and dirty state; reverting cleared both. Holidays Save and continue, overrides, closures, special days and access saves cleared indicators. Admin tab and application-link prompts expose all three choices. Failed Save and continue stays in Admin with edits; Cancel retains and Discard clears. Staff blank-value validation blocks navigation; discard restores controlled numeric drafts. Shop Time and Sales staff interaction coverage is reused where their adapter did not change.

Invalid second job line: Width/Height explanations, width focus, zero hours-review requests and retained customer edit. After correcting/applying both fields: zero diagnostics, one hours-review request, retained customer edit. Live final Preview entry shows the isolated synthetic-acceptance sign-in page. No real account or customer mutation was exercised.

Limitations: local Playwright Chromium remains unavailable (prior official download denied); hosted synthetic checks are interaction evidence, not authenticated database persistence or physical-device acceptance. Lint retains two new token-guarded effect dependency warnings in DoorLineWorkspace and one pre-existing JobHeaderForm warning; zero errors. Synthetic bundle size advisory remains. Prior accepted ui.2 layout verification is reused.

## Preservation and owner checks

Recovery branches recovery/interface-ui2-accepted at 36c6ffb and recovery/interface-ui2-acceptance at bc02457 remain available. Remote source tree identities: development 412f880c011410e8504ec064d9c20855b3ac7827; acceptance b49e8d82d8b07fc96283e2db29df16983173d798.

Production remains READY at 0c6c4433b5e589f8760637a7b49d712c27e5a6f0 / dpl_47ppbmnR12xPTXE1HXy1bnyibKia. Stable Test remains READY at 00683d834907934b250aab5d709a113f7680e518 / dpl_BcQuAybqfknEWBPPrjytx2dGELFM. No migrations, customer edits, real credential/permission changes, emails, printing, Production/stable Test deployments or production promotions occurred. No new customer-data fingerprint certification is claimed.

Owner: use designated isolated acceptance records to confirm saved/failed Admin edits, three-way navigation and job error correction on normal devices. Confirm completed-production action feedback. Review unchanged accepted layout/functionality, then give final acceptance and separate explicit Production release authorization. Production is held pending that authorization.
