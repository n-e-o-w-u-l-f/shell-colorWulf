#!/bin/sh
set -eu
root=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
for file in "$root/src/shell-color-freebsd.sh" "$root/bin/shell-color-freebsd" "$root/install/install-freebsd.sh"; do sh -n "$file"; done
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
HOME=$tmp/home; export HOME
mkdir -p "$HOME"
for path in 'one\slash' "dollar\$sign" 'a`tick' 'a"quote' "a'quote" 'line
break'; do
  bad="$HOME/$path"
  if sh "$root/install/install-freebsd.sh" --prefix "$bad" >/dev/null 2>&1; then
    printf '%s\n' 'Unsafe startup path accepted' >&2
    exit 1
  else
    [ "$?" -eq 2 ]
  fi
  [ ! -e "$bad" ]
done
[ ! -e "$HOME/.shrc" ]
[ ! -e "$HOME/.profile" ]
sh "$root/install/install-freebsd.sh" --prefix "$HOME/with spaces" --no-modify-rc >/dev/null
[ -x "$HOME/with spaces/bin/shell-color-freebsd" ]
printf '%s\n' '# custom shrc' > "$HOME/.shrc"
printf '%s\n' '# custom profile' > "$HOME/.profile"
ENV="$tmp/installer-env" sh "$root/install/install-freebsd.sh" >/dev/null
if grep -Fq "$tmp/installer-env" "$HOME/.profile"; then exit 1; fi
sh "$root/install/install-freebsd.sh" >/dev/null
[ "$(grep -c '^# >>> shell-color-freebsd >>>' "$HOME/.shrc")" -eq 1 ]
[ "$(grep -c '^# >>> shell-color-freebsd-login >>>' "$HOME/.profile")" -eq 1 ]
grep -Fqx '# custom shrc' "$HOME/.shrc"
grep -Fqx '# custom profile' "$HOME/.profile"
[ -x "$HOME/.local/bin/shell-color-freebsd" ]
[ -r "$HOME/.local/share/shell-color/shell-color-freebsd.sh" ]
"$HOME/.local/bin/shell-color-freebsd" --set 85 >/dev/null
"$HOME/.local/bin/shell-color-freebsd" --style brackets >/dev/null
[ "$(cat "$HOME/.config/shell-color/color")" = 85 ]
[ "$(cat "$HOME/.config/shell-color/ps1_style")" = brackets ]
if "$HOME/.local/bin/shell-color-freebsd" --set '85;bad' >/dev/null 2>&1; then exit 1; fi
if "$HOME/.local/bin/shell-color-freebsd" --set 999 >/dev/null 2>&1; then exit 1; fi
(
    SHELL_COLOR_FREEBSD_TEST=1; export SHELL_COLOR_FREEBSD_TEST
    TERM=xterm-256color; export TERM
    NO_COLOR=''; export NO_COLOR
    PS1='OWNER> '
    . "$root/src/shell-color-freebsd.sh"
    [ "$SHELL_COLOR_FREEBSD_ORIGINAL_PS1" = 'OWNER> ' ]
    [ "$SHELL_COLOR_FREEBSD_ACTIVE" = 1 ]
    case $PS1 in *'\u@\h \w'*'\$ '*) ;; *) printf 'Bad FreeBSD sh prompt: %s\n' "$PS1" >&2; exit 1 ;; esac
    case $PS1 in *'\[\e[38;5;85m\]'*) ;; *) printf 'Missing FreeBSD color delimiters\n' >&2; exit 1 ;; esac
    . "$root/src/shell-color-freebsd.sh"
    shell_color_freebsd_disable
    [ "$PS1" = 'OWNER> ' ]
    NO_COLOR=1; export NO_COLOR
    . "$root/src/shell-color-freebsd.sh"
    case $PS1 in *'\['*) printf 'NO_COLOR ignored\n' >&2; exit 1 ;; esac
)
"$HOME/.local/bin/shell-color-freebsd" --style keep >/dev/null
(
    SHELL_COLOR_FREEBSD_TEST=1; export SHELL_COLOR_FREEBSD_TEST
    TERM=xterm-256color; export TERM
    NO_COLOR=''; export NO_COLOR
    PS1='ORIGINAL! '
    . "$root/src/shell-color-freebsd.sh"
    [ "$PS1" = 'ORIGINAL! ' ]
)
printf 'FreeBSD sh adapter safety tests passed.\n'
