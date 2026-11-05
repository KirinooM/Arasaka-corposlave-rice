# Security, privacy, and support

## Private repository is not secret storage

This repository is private to its owner and explicitly invited collaborators. Anyone granted access may be able to download its contents. Do not store passwords, OAuth tokens, browser databases, session cookies, private keys, employer/customer data, recovery codes or private configuration exports here.

Do not make this repository public without reviewing **all commits and their history**, not just the latest files.

## Lock-screen considerations

The custom Hyprlock renderer changes visual feedback, not PAM/authentication logic. It is a user-built patch, not security-reviewed software. The system-provided Hyprlock binary remains the fallback. Verify terminal access and the ability to recover the session before testing a custom locker.

## Operation

Scripts should be reviewed before execution. They are documented for a single host and may break after rolling-release updates. No support SLA, monitoring, or promised maintenance exists. Repairs are at the discretion of the owner.

## Reporting

This is a personal archive, not a public issue-tracker or packaged project. If invited collaborators find a defect, contact the repository owner privately. Do not share private system details in issues or screenshots.
