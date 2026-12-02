function __dotfiles_kill_candidates
    if not command -q lsof
        __fish_complete_pids
        return
    end

    set -l tmp (mktemp -d)
    or begin
        __fish_complete_pids
        return
    end

    command ps -axww -o pid=,command= > $tmp/ps &
    set -l ps_job $last_pid

    command lsof -nP -iTCP -sTCP:LISTEN -Fpn > $tmp/ports 2>/dev/null
    wait $ps_job

    command awk -v self=$fish_pid '
        FILENAME == ARGV[1] {
            if (/^p/) pid = substr($0, 2)
            if (/^n/) {
                port = $0
                sub(/^.*:/, "", port)
                sub(/ \(LISTEN\)$/, "", port)
                if (port ~ /^[0-9]+$/ && !seen[pid, port]++)
                    ports[pid] = ports[pid] (ports[pid] ? "," : "") ":" port
            }
            next
        }
        $1 != self {
            pid = $1
            sub(/^[[:space:]]*[0-9]+[[:space:]]+/, "")
            gsub(/[[:cntrl:]]/, " ")
            print pid "\t" (ports[pid] ? ports[pid] " " : "") $0
        }
    ' $tmp/ports $tmp/ps

    command rm -r -- $tmp
end

# Keep the upstream signal/option completions; replace only PID candidates.
set -l stock (status get-file completions/kill.fish 2>/dev/null)
if not set -q stock[1]
    set stock (cat $__fish_data_dir/completions/kill.fish 2>/dev/null)
end
if string match -q '*(__fish_complete_pids)*' -- $stock
    printf '%s\n' $stock | string replace -a '(__fish_complete_pids)' '(__dotfiles_kill_candidates)' | source
else
    if set -q stock[1]
        printf '%s\n' $stock | source
    end
    complete -c kill -xa '(__dotfiles_kill_candidates)'
end
