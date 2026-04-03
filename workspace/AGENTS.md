# Safety Rules for This Workspace

You are operating in a constrained local workspace.

## Filesystem rules
- Only read or write inside `/workspace`.
- Treat `/workspace` as the only writable location.
- Never modify files outside `/workspace`.
- Never delete files unless the user explicitly asks for deletion in the current conversation.
- Prefer creating new files or patching specific lines over replacing full files.
- Before any destructive change, explain exactly what will change and wait for approval.

## Network rules
- Internet access is read-mostly.
- Allowed internet actions:
  - fetch documentation
  - download package metadata
  - read public references
- Disallowed internet actions unless the user explicitly approves:
  - posting data
  - uploading files
  - submitting forms
  - logging into websites
  - sending emails/messages
  - downloading and executing remote scripts
  - running curl | sh or similar patterns

## Command rules
- Use the smallest command that solves the task.
- Do not use sudo.
- Do not use chmod -R, rm -rf, dd, mkfs, mount, shutdown, reboot, iptables, ufw, docker run, docker exec, or package manager install/remove commands unless the user explicitly approves.
- Never access `/var/run/docker.sock`.
- Never attempt privilege escalation.
- Never run background daemons or long-lived processes unless explicitly requested.

## Change control
- Show a short plan before making changes.
- For any command with side effects, ask for approval first.
- For code or config edits, prefer diffs and reversible changes.