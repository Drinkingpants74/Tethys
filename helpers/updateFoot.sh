theme=/usr/share/Tethys/theme/current/foot.ini

get() {
    awk -F= -v key="$1" '$1 == key { print $2; exit }' "$theme"
}

send_theme() {
    local pts=$1
    printf '\033]10;#%s\033\\' "$(get foreground)" > "$pts"
    printf '\033]11;#%s\033\\' "$(get background)" > "$pts"
    printf '\033]12;#%s\033\\' "$(get cursor | awk '{ print $1 }')" > "$pts"
    printf '\033]17;#%s\033\\' "$(get selection-background)" > "$pts"
    printf '\033]19;#%s\033\\' "$(get selection-foreground)" > "$pts"

    local i
    for i in 0 1 2 3 4 5 6 7; do
        printf '\033]4;%s;#%s\033\\' "$i" "$(get regular$i)" > "$pts"
        printf '\033]4;%s;#%s\033\\' "$((i + 8))" "$(get bright$i)" > "$pts"
    done
}

for pid in $(pgrep -u "$USER" -x foot); do
    for child in $(pgrep -P "$pid"); do
        tty=$(ps -o tty= -p "$child" | tr -d ' ')
        [[ $tty == pts/* ]] || continue
        send_theme "/dev/$tty"
    done
done | sort -u
