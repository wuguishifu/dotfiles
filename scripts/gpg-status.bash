#!/usr/bin/env bash
# gpg-status: show whether each secret key's passphrase is cached in gpg-agent.
#
#   gpg-status           list every secret key and whether it is locked or unlocked
#   gpg-status --git     check only git's signing key (user.signingkey)
#
# Exit codes: 0 = signing key(s) unlocked, 1 = a signing key is locked, 2 = error.
# Encryption-only subkeys are listed but don't affect the result.

set -uo pipefail

want=""
if [[ "${1:-}" == "--git" ]]; then
  want=$(git config --get user.signingkey) || { echo "error: git user.signingkey is not set" >&2; exit 2; }
  want=${want%!}          # drop a trailing "!" (exact-subkey marker)
  want=$(printf '%s' "$want" | tr '[:lower:]' '[:upper:]')   # bash 3.2-safe (macOS)
fi

listing=$(gpg --list-secret-keys --with-colons --with-keygrip ${want:+"$want"} 2>/dev/null) \
  || { echo "error: no matching secret key${want:+ for $want}" >&2; exit 2; }

any_locked=0
while IFS=$'\t' read -r kind keyid caps grip; do
  if [[ "$kind" == UID ]]; then
    printf '%s\n' "$keyid"
    continue
  fi
  cached=$(gpg-connect-agent "keyinfo $grip" /bye 2>/dev/null | awk '$1=="S"{print $7}')
  if [[ "$cached" == 1 ]]; then
    state="unlocked"
  else
    state="LOCKED"
    # Only signing-capable keys decide the result (that's what git commit -S needs).
    [[ "$caps" == *S* ]] && any_locked=1
  fi
  printf '  %-3s  %-16s  %-6s  %s\n' "$kind" "$keyid" "[$caps]" "$state"
done < <(printf '%s\n' "$listing" | awk -F: '
  function flush() {
    if (n) { print "UID\t" (uid != "" ? uid : "(no user id)"); for (i = 1; i <= n; i++) print rows[i] }
    n = 0; uid = ""
  }
  $1 == "sec" { flush(); kind = "sec"; keyid = $5; caps = $12 }
  $1 == "ssb" { kind = "ssb"; keyid = $5; caps = $12 }
  $1 == "grp" { c = caps; gsub(/[A-Z]/, "", c); rows[++n] = kind "\t" keyid "\t" toupper(c) "\t" $10 }
  $1 == "uid" && uid == "" { uid = $10; gsub(/\\x3a/, ":", uid) }
  END { flush() }
')

if (( any_locked )); then
  echo "Result: LOCKED — unlock by running 'echo | gpg --clearsign${want:+ -u $want} >/dev/null' in an interactive terminal."
  exit 1
fi
echo "Result: unlocked"
exit 0
