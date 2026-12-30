#!/usr/bin/env fish

if type -q uwsm; and uwsm check is-active >/dev/null 2>&1
    uwsm stop
else if type -q hyprctl
    hyprctl dispatch 'hl.dsp.exit()'
end
