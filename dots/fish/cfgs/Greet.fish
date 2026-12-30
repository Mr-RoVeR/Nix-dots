set fish_greeting
set -gx VIRTUAL_ENV_DISABLE_PROMPT 1
set -gx MANPAGER "sh -c 'bat -l man -p'"
set -gx SHELL /run/current-system/sw/bin/fish

if status --is-interactive
    set -q __done_min_cmd_duration; or set -U __done_min_cmd_duration 10000
    set -q __done_notification_urgency_level; or set -U __done_notification_urgency_level low
    if type -q starship
        starship init fish | source
    end
end
