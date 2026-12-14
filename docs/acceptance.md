# Manual acceptance checklist

Use only a disposable Windows VM snapshot or a fresh test user with synthetic data. Never use a customer's real browsing history, documents, print jobs or Recycle Bin for these tests. Record exact script commit, Windows build, Office edition and PowerShell version. CI fixtures are not a substitute for this checklist.

| Target | Windows PowerShell 5.1 | PowerShell 7 |
| --- | --- | --- |
| Windows 10 + Office 2021 | Pending | Pending |
| Windows 10 + Office 2024 (where supported by installation) | Pending | Pending |
| Windows 11 + Office 2021 | Pending | Pending |
| Windows 11 + Office 2024 | Pending | Pending |
| Windows 11 + Microsoft 365 | Pending | Pending |

## Launch and language

- Launch via reviewed local script, then verify HTTPS content/checksum against the deployed commit.
- Verify default Hungarian even with English Windows UI; L > E switches to English; L > H switches back.
- Test local -Language Auto, -Language en, -Mode Scan, -Mode Inventory, -Mode Overview.
- Verify confirmation I works in Hungarian, Y in English, Enter/N cancels. No destructive operation runs on startup.

## History

- Create test Word, Excel and PowerPoint documents, open/save them and pin one; close Office.
- Execute Privacy > Office history. Verify recent lists, pins and recent folders; verify actual files, opening, activation and sign-in still work.
- Exercise Explorer history, Quick Access reset and guided Windows Activity History. Record version-specific behavior.
- Exercise 7-Zip with test folder and copy history; verify favorites, panel paths and archive files remain.
- Check browser history only via native UI and note sync limitations.

## Caches and reports

- Create browser profiles with test cookies, bookmarks and browsing history; close processes fully.
- Run read-only scan, decline cleanup, verify files remain. Then confirm only selected cache cleanup.
- Verify Chrome, Edge, Firefox and Brave cache behavior separately. Verify unrelated profile data and saved sessions.
- Check old/recent temp files, locked files and junctions with synthetic test fixtures.
- Confirm standard cleanup excludes GPU-specific optional caches, Recycle Bin and repair actions.
- Export a local report; inspect for no usernames or personal filenames in contents.
- Check current-user Recycle Bin only with synthetic deleted files; reject incorrect token, then type EMPTY only when intended.

## Repair

- Verify non-admin refusals and native-bitness check before system repair.
- In an isolated test VM with no actual print workload, enqueue a synthetic print job and validate spooler reset, service state and printing afterward.
- Test supported DNS, Store and DISM/SFC operations separately as needed. Do not combine disruptive actions with ordinary cleanup.
- Record any unexpected behavior as a GitHub issue; restore snapshot before testing another OS.

## Release gate

- Latest source CI green (both PowerShell editions and Docker).
- Manual results recorded; no unresolved data-loss or authorization regressions.
- Deploy reviewed commit; validate /healthz, TLS, root script and SHA-256.
- Keep prior image/commit available for rollback. Do not advertise secure erasure or claim cloud histories are cleared.
